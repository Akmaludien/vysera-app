import '../workflow_runtime.dart';

/// Pauses a running workflow run.
class PauseWorkflowUseCase {
  final WorkflowRuntime runtime;

  PauseWorkflowUseCase(this.runtime);

  void execute(String runId) => runtime.pauseRun(runId);
}
