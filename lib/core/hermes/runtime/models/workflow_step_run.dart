import 'workflow_status.dart';

/// Live state of a single step within a workflow run.
class WorkflowStepRun {
  /// Step definition id this run belongs to.
  final String stepId;

  /// Live status.
  WorkflowStepStatus status;

  /// Payload returned by the tool/LLM when successful.
  dynamic result;

  /// Error message when failed.
  String? error;

  /// Number of retry attempts consumed.
  int retryCount;

  /// Wall-clock time spent executing this step.
  Duration duration;

  /// When the step started.
  DateTime? startedAt;

  /// When the step finished.
  DateTime? finishedAt;

  WorkflowStepRun({
    required this.stepId,
    this.status = WorkflowStepStatus.pending,
    this.result,
    this.error,
    this.retryCount = 0,
    this.duration = Duration.zero,
    this.startedAt,
    this.finishedAt,
  });

  Map<String, dynamic> toJson() => {
        'stepId': stepId,
        'status': status.name,
        'result': result,
        'error': error,
        'retryCount': retryCount,
        'durationMs': duration.inMilliseconds,
        'startedAt': startedAt?.toIso8601String(),
        'finishedAt': finishedAt?.toIso8601String(),
      };

  factory WorkflowStepRun.fromJson(Map<String, dynamic> json) {
    return WorkflowStepRun(
      stepId: json['stepId'] as String,
      status: WorkflowStepStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => WorkflowStepStatus.pending,
      ),
      result: json['result'],
      error: json['error'] as String?,
      retryCount: json['retryCount'] as int? ?? 0,
      duration: Duration(milliseconds: json['durationMs'] as int? ?? 0),
      startedAt: json['startedAt'] != null
          ? DateTime.tryParse(json['startedAt'] as String)
          : null,
      finishedAt: json['finishedAt'] != null
          ? DateTime.tryParse(json['finishedAt'] as String)
          : null,
    );
  }
}
