import 'workflow_run.dart';

/// Aggregated outcome of a workflow run, returned by the runtime.
class WorkflowResult {
  final WorkflowRun run;
  final bool success;
  final dynamic output;
  final String? error;
  final Duration duration;

  const WorkflowResult({
    required this.run,
    required this.success,
    this.output,
    this.error,
    this.duration = Duration.zero,
  });

  Map<String, dynamic> toJson() => {
        'runId': run.id,
        'workflowId': run.workflowId,
        'success': success,
        'output': output,
        'error': error,
        'durationMs': duration.inMilliseconds,
        'status': run.status.name,
      };
}
