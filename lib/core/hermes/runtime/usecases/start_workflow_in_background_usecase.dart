import '../background/background_executor.dart';
import '../workflow_runtime.dart';

/// Starts a workflow in the background (fire-and-forget, tracked).
class StartWorkflowInBackgroundUseCase {
  final WorkflowRuntime runtime;

  StartWorkflowInBackgroundUseCase(this.runtime);

  BackgroundExecution execute(
    String workflowId, {
    Map<String, dynamic> input = const {},
    String? runId,
  }) {
    return runtime.startRunInBackground(
      workflowId,
      input: input,
      runId: runId,
    );
  }
}
