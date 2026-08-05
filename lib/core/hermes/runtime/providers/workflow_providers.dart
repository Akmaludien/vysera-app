import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/network/providers/ai_network_providers.dart';
import '../../plugins/providers/plugin_providers.dart';
import '../agent/agent_loop.dart';
import '../models/workflow_definition.dart';
import '../models/workflow_run.dart';
import '../persistence/workflow_persistence.dart';
import '../workflow_runtime.dart';
import '../usecases/cancel_workflow_usecase.dart';
import '../usecases/inspect_workflow_usecase.dart';
import '../usecases/list_workflows_usecase.dart';
import '../usecases/pause_workflow_usecase.dart';
import '../usecases/register_workflow_usecase.dart';
import '../usecases/resume_workflow_usecase.dart';
import '../usecases/start_workflow_in_background_usecase.dart';
import '../usecases/start_workflow_usecase.dart';

/// In-memory workflow persistence (swap for a durable backend later).
final workflowPersistenceProvider = Provider<WorkflowPersistence>((ref) {
  return InMemoryWorkflowPersistence();
});

/// The agent loop: executes workflow definitions step-by-step using the
/// plugin executor (tools) and the LLM gateway (llm steps).
final agentLoopProvider = Provider<AgentLoop>((ref) {
  return AgentLoop(
    pluginExecutor: ref.watch(pluginExecutorProvider),
    llmGateway: ref.watch(llmGatewayProvider),
  );
});

/// The workflow runtime orchestrator — the public facade of the agent runtime.
final workflowRuntimeProvider = Provider<WorkflowRuntime>((ref) {
  final runtime = WorkflowRuntime(
    agentLoop: ref.watch(agentLoopProvider),
    persistence: ref.watch(workflowPersistenceProvider),
  );
  ref.onDispose(runtime.dispose);
  return runtime;
});

/// Reactive list of registered workflow definitions.
final workflowsProvider = NotifierProvider<WorkflowsNotifier, List<WorkflowDefinition>>(
  WorkflowsNotifier.new,
);

class WorkflowsNotifier extends Notifier<List<WorkflowDefinition>> {
  @override
  List<WorkflowDefinition> build() {
    return ref.watch(workflowRuntimeProvider).definitions;
  }

  void refresh() {
    state = ref.read(workflowRuntimeProvider).definitions;
  }
}

/// Reactive list of workflow runs.
final workflowRunsProvider = NotifierProvider<WorkflowRunsNotifier, List<WorkflowRun>>(
  WorkflowRunsNotifier.new,
);

class WorkflowRunsNotifier extends Notifier<List<WorkflowRun>> {
  @override
  List<WorkflowRun> build() {
    return ref.watch(workflowRuntimeProvider).runs;
  }

  void refresh() {
    state = ref.read(workflowRuntimeProvider).runs;
  }
}

// --- Use case providers ---
final registerWorkflowUseCaseProvider = Provider<RegisterWorkflowUseCase>((ref) {
  return RegisterWorkflowUseCase(ref.watch(workflowRuntimeProvider));
});

final listWorkflowsUseCaseProvider = Provider<ListWorkflowsUseCase>((ref) {
  return ListWorkflowsUseCase(ref.watch(workflowRuntimeProvider));
});

final startWorkflowUseCaseProvider = Provider<StartWorkflowUseCase>((ref) {
  return StartWorkflowUseCase(ref.watch(workflowRuntimeProvider));
});

final startWorkflowInBackgroundUseCaseProvider =
    Provider<StartWorkflowInBackgroundUseCase>((ref) {
  return StartWorkflowInBackgroundUseCase(ref.watch(workflowRuntimeProvider));
});

final cancelWorkflowUseCaseProvider = Provider<CancelWorkflowUseCase>((ref) {
  return CancelWorkflowUseCase(ref.watch(workflowRuntimeProvider));
});

final pauseWorkflowUseCaseProvider = Provider<PauseWorkflowUseCase>((ref) {
  return PauseWorkflowUseCase(ref.watch(workflowRuntimeProvider));
});

final resumeWorkflowUseCaseProvider = Provider<ResumeWorkflowUseCase>((ref) {
  return ResumeWorkflowUseCase(ref.watch(workflowRuntimeProvider));
});

final inspectWorkflowUseCaseProvider = Provider<InspectWorkflowUseCase>((ref) {
  return InspectWorkflowUseCase(ref.watch(workflowRuntimeProvider));
});
