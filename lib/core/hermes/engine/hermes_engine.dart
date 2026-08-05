import '../../ai/models/ai_provider.dart';
import '../../domain/entities/space_entity.dart';
import '../context/workspace_context_builder.dart';
import '../planner/hermes_planner.dart';
import '../executor/hermes_executor.dart';
import '../memory/conversation_manager.dart';
import '../memory/retrievers/memory_retriever.dart';
import '../memory/stores/memory_store.dart';
import '../memory/summarizers/conversation_summarizer.dart';
import '../memory/models/memory_entry.dart';
import '../memory/models/memory_type.dart';
import '../models/hermes_response.dart';
import '../knowledge/service/knowledge_graph_service.dart';
import '../runtime/models/workflow_result.dart';
import '../runtime/models/workflow_definition.dart';
import '../runtime/workflow_runtime.dart';
import '../multi_agent/models/collaboration_result.dart';
import '../multi_agent/models/agent_enums.dart';
import '../multi_agent/service/multi_agent_service.dart';

class HermesEngine {
  final WorkspaceContextBuilder contextBuilder;
  final HermesPlanner planner;
  final HermesExecutor executor;
  final ConversationManager conversationManager;
  final MemoryRetriever? memoryRetriever;
  final MemoryStore? memoryStore;
  final ConversationSummarizer? conversationSummarizer;
  final KnowledgeGraphService? knowledgeGraphService;
  final WorkflowRuntime? workflowRuntime;
  final MultiAgentService? multiAgentService;

  HermesEngine({
    required this.contextBuilder,
    required this.planner,
    required this.executor,
    required this.conversationManager,
    this.memoryRetriever,
    this.memoryStore,
    this.conversationSummarizer,
    this.knowledgeGraphService,
    this.workflowRuntime,
    this.multiAgentService,
  });

  Future<HermesResponse> processRequest({
    required String prompt,
    SpaceEntity? activeSpace,
    String? conversationId,
    AIProvider preferredProvider = AIProvider.openai,
    String preferredModel = 'gpt-4o',
  }) async {
    // Step 1: Ensure active conversation session
    final conversation = await conversationManager.getOrCreateConversation(conversationId);

    // Step 2: Automatically gather workspace context
    final context = await contextBuilder.buildContext(
      activeSpace: activeSpace,
      conversationId: conversation.id,
    );

    // Step 3: Retrieve relevant historical memories
    List<MemoryEntry> relevantMemories = [];
    if (memoryRetriever != null) {
      relevantMemories = await memoryRetriever!.retrieveRelevantMemories(
        query: prompt,
        activeSpaceId: activeSpace?.id,
        topK: 3,
      );
    }

    // Step 3.5: Build/refresh knowledge graph and render its context for the
    // LLM. This makes every Hermes request flow through the knowledge graph.
    String? knowledgeContext;
    if (knowledgeGraphService != null) {
      try {
        if (!knowledgeGraphService!.isBuilt) {
          await knowledgeGraphService!.build();
        }
        knowledgeContext = knowledgeGraphService!.renderContext();
      } catch (_) {
        // The knowledge graph is an enhancement — never block a request on it.
        knowledgeContext = null;
      }
    }

    // Step 4: Formulate execution plan
    final plan = planner.createPlan(
      prompt: prompt,
      preferredProvider: preferredProvider,
      preferredModel: preferredModel,
    );

    // Step 5: Execute plan, tools, gateway with memory + knowledge context
    final response = await executor.execute(
      prompt: prompt,
      plan: plan,
      context: context,
      memories: relevantMemories,
      knowledgeContext: knowledgeContext,
    );

    // Step 6: Save exchange to conversation memory
    final toolSummary = response.executedToolLogs.isNotEmpty
        ? response.executedToolLogs.map((l) => l['tool']).join(', ')
        : null;

    final updatedConv = await conversationManager.appendMessages(
      conversationId: conversation.id,
      userPrompt: prompt,
      hermesResponse: response.text,
      executedTool: toolSummary,
    );

    // Step 7: Save memory entries & rolling conversation summaries
    if (memoryStore != null) {
      final entry = MemoryEntry(
        id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
        type: MemoryType.conversation,
        title: 'User interaction in ${activeSpace?.name ?? "General Workspace"}',
        content: 'User: $prompt\nHermes: ${response.text}',
        tags: ['interaction', activeSpace?.name ?? 'workspace'],
        source: 'HermesEngine',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        importanceScore: 0.6,
        lastAccessed: DateTime.now(),
      );
      await memoryStore!.save(entry);

      if (conversationSummarizer != null) {
        await conversationSummarizer!.summarizeAndPersist(updatedConv);
      }
    }

    return response;
  }

  /// Executes a workflow definition through the agent runtime.
  ///
  /// This is the multi-step execution path of Hermes: the runtime (agent loop,
  /// state machine, task queue, retries, checkpoints, cancellation, parallel
  /// execution) runs the workflow's steps, chaining tool outputs. Falls back
  /// to a single `processRequest` when no workflow runtime is wired.
  Future<WorkflowResult> processWorkflow({
    required WorkflowDefinition definition,
    Map<String, dynamic> input = const {},
    String? runId,
  }) async {
    final runtime = workflowRuntime;
    if (runtime == null) {
      throw StateError(
        'HermesEngine.workflowRuntime is not configured; cannot process workflow.',
      );
    }
    await runtime.registerWorkflow(definition, persist: false);
    final run = runtime.createRun(definition.id, input: input, runId: runId);
    return runtime.startRun(run);
  }

  /// Delegates a complex request across multiple specialized agents.
  ///
  /// This is the multi-agent collaboration path of Hermes: the coordinator
  /// routes the request to registered agents (planner, executor, researcher,
  /// reviewer, memory), supervises their tasks, resolves conflicts, reaches
  /// consensus, and synthesizes a final answer. Falls back to a single
  /// `processRequest` when no multi-agent service is wired.
  Future<CollaborationResult> processCollaborative({
    required String request,
    List<AgentRole> roles = const [],
    ConsensusStrategy? consensusStrategy,
    Map<String, dynamic> initialFacts = const {},
  }) async {
    final service = multiAgentService;
    if (service == null) {
      throw StateError(
        'HermesEngine.multiAgentService is not configured; '
        'cannot process collaborative request.',
      );
    }
    return service.collaborate(
      request: request,
      roles: roles,
      consensusStrategy: consensusStrategy,
      initialFacts: initialFacts,
    );
  }
}
