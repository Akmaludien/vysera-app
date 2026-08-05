import '../models/workflow_checkpoint.dart';
import '../models/workflow_run.dart';
import '../workflow_runtime.dart';

/// Inspects workflow runs and checkpoints.
class InspectWorkflowUseCase {
  final WorkflowRuntime runtime;

  InspectWorkflowUseCase(this.runtime);

  List<WorkflowRun> runs() => runtime.runs;

  WorkflowRun? run(String runId) => runtime.run(runId);

  Future<WorkflowCheckpoint?> checkpoint(String runId) =>
      runtime.checkpointFor(runId);
}
