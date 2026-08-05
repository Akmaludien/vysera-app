import '../models/workflow_result.dart';
import '../workflow_runtime.dart';

/// Resumes a workflow run from its latest checkpoint.
class ResumeWorkflowUseCase {
  final WorkflowRuntime runtime;

  ResumeWorkflowUseCase(this.runtime);

  Future<WorkflowResult> execute(String runId) => runtime.resumeRun(runId);
}
