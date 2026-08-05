import 'retry_policy.dart';
import 'workflow_status.dart';

/// A unit of work in the task queue.
///
/// Tasks are lightweight executable units (typically a tool invocation or a
/// chunk of a workflow step) that flow through the [TaskQueue]. Each task
/// carries its own retry policy and can be cancelled.
class WorkflowTask {
  /// Unique task id.
  final String id;

  /// Action to perform (tool name or operation key).
  final String action;

  /// Arguments for the action.
  final Map<String, dynamic> args;

  /// Optional owning run id (for correlation).
  final String? runId;

  /// Optional owning step id.
  final String? stepId;

  /// Live status.
  TaskStatus status;

  /// Retry policy for this task.
  final RetryPolicy retryPolicy;

  /// Number of attempts consumed.
  int attemptCount;

  /// Result payload when completed.
  dynamic result;

  /// Error message when failed.
  String? error;

  /// When the task was created.
  final DateTime createdAt;

  WorkflowTask({
    required this.id,
    required this.action,
    this.args = const {},
    this.runId,
    this.stepId,
    this.status = TaskStatus.queued,
    this.retryPolicy = const RetryPolicy.none(),
    this.attemptCount = 0,
    this.result,
    this.error,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isFinished =>
      status == TaskStatus.completed ||
      status == TaskStatus.failed ||
      status == TaskStatus.cancelled;

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'args': args,
        'runId': runId,
        'stepId': stepId,
        'status': status.name,
        'retryPolicy': retryPolicy.toJson(),
        'attemptCount': attemptCount,
        'result': result,
        'error': error,
        'createdAt': createdAt.toIso8601String(),
      };

  factory WorkflowTask.fromJson(Map<String, dynamic> json) {
    return WorkflowTask(
      id: json['id'] as String,
      action: json['action'] as String,
      args: json['args'] as Map<String, dynamic>? ?? const {},
      runId: json['runId'] as String?,
      stepId: json['stepId'] as String?,
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.queued,
      ),
      retryPolicy: RetryPolicy.fromJson(
        json['retryPolicy'] as Map<String, dynamic>? ?? const {},
      ),
      attemptCount: json['attemptCount'] as int? ?? 0,
      result: json['result'],
      error: json['error'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
