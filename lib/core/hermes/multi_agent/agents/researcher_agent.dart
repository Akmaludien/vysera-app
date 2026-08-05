import '../../knowledge/service/knowledge_graph_service.dart';
import '../../memory/stores/memory_store.dart';
import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/shared_context.dart';
import 'hermes_agent.dart';

/// Researcher agent — gathers information from the knowledge graph, memory,
/// and tools.
///
/// Uses the existing [KnowledgeGraphService] and [MemoryStore] to research a
/// query. Findings are written to the shared context for other agents.
class ResearcherAgent extends HermesAgent {
  final KnowledgeGraphService? knowledgeGraphService;
  final MemoryStore? memoryStore;

  ResearcherAgent({
    this.knowledgeGraphService,
    this.memoryStore,
  }) : super(AgentDescriptor(
          id: 'researcher',
          name: 'Researcher Agent',
          role: AgentRole.researcher,
          description:
              'Researches queries using the knowledge graph and memory store.',
          capabilities: const ['research', 'search', 'knowledge', 'memory'],
        ));

  @override
  Future<AgentResponse> process(
    AgentTask task, {
    SharedContext? context,
  }) {
    return guardBusy(() async {
      final query = task.input['query'] as String? ?? task.objective;
      final findings = <String, dynamic>{};

      // 1. Knowledge graph semantic search.
      if (knowledgeGraphService != null && knowledgeGraphService!.isBuilt) {
        try {
          final nodes = knowledgeGraphService!.search(query, limit: 5);
          findings['graphNodes'] = nodes
              .map((n) => {
                    'id': n.id,
                    'type': n.type.name,
                    'label': n.label,
                    'summary': n.summary,
                  })
              .toList();
        } catch (_) {
          // Knowledge graph is best-effort.
        }
      }

      // 2. Memory search.
      if (memoryStore != null) {
        final memories = await memoryStore!.search(query: query, limit: 5);
        findings['memories'] = memories
            .map((m) => {
                  'id': m.id,
                  'title': m.title,
                  'content': m.content,
                })
            .toList();
      }

      context?.set('research_${task.id}', findings);
      context?.record('researcher gathered findings for "$query"');

      final hasFindings = findings.isNotEmpty &&
          (((findings['graphNodes'] as List?)?.isNotEmpty ?? false) ||
              ((findings['memories'] as List?)?.isNotEmpty ?? false));

      return AgentResponse(
        agentId: id,
        role: role,
        success: true,
        data: findings,
        confidence: hasFindings ? 0.85 : 0.5,
        correlationId: task.correlationId,
      );
    });
  }
}
