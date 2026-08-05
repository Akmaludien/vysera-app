import '../models/workflow_result.dart';
import '../models/workflow_run.dart';
import '../workflow_runtime.dart';

/// Starts a workflow synchronously and awaits the result.
class StartWorkflowUseCase {
  final WorkflowRuntime runtime;

  StartWorkflowUseCase(this.runtime);

  Future<WorkflowResult> execute(
    String workflowId, {
    Map<String, dynamic> input = const {},
    String? runId,
  }) {
    final run = runtime.createRun(workflowId, input: input, runId: runId);
    return runtime.startRun(run);
  }

  Future<WorkflowResult> startRun(WorkflowRun run) => runtime.startRun(run);
}
