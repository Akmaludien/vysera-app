import '../workflow_runtime.dart';

/// Cancels a running workflow run.
class CancelWorkflowUseCase {
  final WorkflowRuntime runtime;

  CancelWorkflowUseCase(this.runtime);

  void execute(String runId) => runtime.cancelRun(runId);
}
