import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../ai/network/providers/ai_network_providers.dart';
import '../../../features/today/providers/today_dashboard_providers.dart';
import '../context/workspace_context_builder.dart';
import '../plugins/plugin_registry.dart';
import '../plugins/providers/plugin_providers.dart';
import '../knowledge/providers/knowledge_graph_providers.dart';
import '../runtime/providers/workflow_providers.dart';
import '../multi_agent/providers/multi_agent_providers.dart';
import '../planner/hermes_planner.dart';
import '../executor/hermes_executor.dart';
import '../memory/conversation_manager.dart';
import '../engine/hermes_engine.dart';
import '../models/hermes_context.dart';
import '../usecases/ask_hermes_usecase.dart';
import '../usecases/build_workspace_context_usecase.dart';
import '../usecases/execute_tool_usecase.dart';
import '../usecases/create_execution_plan_usecase.dart';
import '../memory/providers/hermes_memory_providers.dart';

/// Backwards-compatible alias: the plugin registry is now the single source
/// of truth for tool discovery. Kept so any existing consumers of
/// `toolRegistryProvider` keep compiling.
final toolRegistryProvider = Provider<PluginRegistry>((ref) {
  return ref.watch(pluginRegistryProvider);
});

// --- Workspace Context Builder Provider ---
final workspaceContextBuilderProvider = Provider<WorkspaceContextBuilder>((ref) {
  return WorkspaceContextBuilder(
    spaceRepo: ref.watch(spaceRepoProvider),
    taskRepo: ref.watch(taskRepoProvider),
    noteRepo: ref.watch(noteRepoProvider),
    fileRepo: ref.watch(fileRepoProvider),
    calendarRepo: ref.watch(calendarRepoProvider),
    activityRepo: ref.watch(activityRepoProvider),
    profileRepo: ref.watch(profileRepoProvider),
    conversationRepo: ref.watch(conversationRepoProvider),
  );
});

// --- Current Workspace Context Provider ---
final workspaceContextProvider = FutureProvider<HermesContext>((ref) async {
  final builder = ref.watch(workspaceContextBuilderProvider);
  return builder.buildContext();
});

// --- Hermes Planner Provider ---
final hermesPlannerProvider = Provider<HermesPlanner>((ref) {
  return HermesPlanner(ref.watch(pluginRegistryProvider));
});

// --- Hermes Executor Provider ---
final hermesExecutorProvider = Provider<HermesExecutor>((ref) {
  return HermesExecutor(
    gateway: ref.watch(llmGatewayProvider),
    pluginExecutor: ref.watch(pluginExecutorProvider),
  );
});

// --- Conversation Manager Provider ---
final conversationManagerProvider = Provider<ConversationManager>((ref) {
  return ConversationManager(ref.watch(conversationRepoProvider));
});

// --- Hermes Engine Provider ---
final hermesEngineProvider = Provider<HermesEngine>((ref) {
  return HermesEngine(
    contextBuilder: ref.watch(workspaceContextBuilderProvider),
    planner: ref.watch(hermesPlannerProvider),
    executor: ref.watch(hermesExecutorProvider),
    conversationManager: ref.watch(conversationManagerProvider),
    memoryRetriever: ref.watch(memoryRetrieverProvider),
    memoryStore: ref.watch(memoryStoreProvider),
    conversationSummarizer: ref.watch(conversationSummarizerProvider),
    knowledgeGraphService: ref.watch(knowledgeGraphServiceProvider),
    workflowRuntime: ref.watch(workflowRuntimeProvider),
    multiAgentService: ref.watch(multiAgentServiceProvider).value,
  );
});

// --- UseCase Providers ---
final askHermesUseCaseProvider = Provider<AskHermesUseCase>((ref) {
  return AskHermesUseCase(ref.watch(hermesEngineProvider));
});

final buildWorkspaceContextUseCaseProvider = Provider<BuildWorkspaceContextUseCase>((ref) {
  return BuildWorkspaceContextUseCase(ref.watch(workspaceContextBuilderProvider));
});

final executeToolUseCaseProvider = Provider<ExecuteToolUseCase>((ref) {
  return ExecuteToolUseCase(ref.watch(pluginExecutorProvider));
});

final createExecutionPlanUseCaseProvider = Provider<CreateExecutionPlanUseCase>((ref) {
  return CreateExecutionPlanUseCase(ref.watch(hermesPlannerProvider));
});
