import 'workflow_status.dart';
import 'workflow_step_run.dart';

/// A single execution of a workflow definition.
///
/// A run is a live, mutable object tracking the state machine of a workflow
/// execution: status, per-step runs, input/output, retries, checkpoints and
/// cancellation. The runtime mutates it as execution progresses; persistence
/// serializes it to/from JSON.
class WorkflowRun {
  /// Unique run id.
  final String id;

  /// Workflow definition id this run belongs to.
  final String workflowId;

  /// Human-readable run name (workflow name at start).
  final String name;

  /// Live run status.
  WorkflowRunStatus status;

  /// Input parameters for the workflow.
  final Map<String, dynamic> input;

  /// Final aggregated output (when completed).
  dynamic output;

  /// Per-step live state, keyed by step id.
  final Map<String, WorkflowStepRun> stepRuns;

  /// Ordered step ids (execution order).
  final List<String> stepOrder;

  /// Error message when failed/cancelled.
  String? error;

  /// Total wall-clock duration.
  Duration duration;

  /// When the run was created.
  final DateTime createdAt;

  /// When the run started executing.
  DateTime? startedAt;

  /// When the run finished.
  DateTime? finishedAt;

  /// Whether cancellation was requested.
  bool cancellationRequested;

  /// Number of steps completed.
  int completedSteps;

  WorkflowRun({
    required this.id,
    required this.workflowId,
    required this.name,
    this.status = WorkflowRunStatus.pending,
    this.input = const {},
    this.output,
    Map<String, WorkflowStepRun>? stepRuns,
    List<String>? stepOrder,
    this.error,
    this.duration = Duration.zero,
    DateTime? createdAt,
    this.startedAt,
    this.finishedAt,
    this.cancellationRequested = false,
    this.completedSteps = 0,
  })  : stepRuns = stepRuns ?? {},
        stepOrder = stepOrder ?? [],
        createdAt = createdAt ?? DateTime.now();

  bool get isActive =>
      status == WorkflowRunStatus.pending ||
      status == WorkflowRunStatus.running ||
      status == WorkflowRunStatus.paused ||
      status == WorkflowRunStatus.resumed;

  bool get isFinished =>
      status == WorkflowRunStatus.completed ||
      status == WorkflowRunStatus.failed ||
      status == WorkflowRunStatus.cancelled;

  void requestCancellation() {
    cancellationRequested = true;
  }

  /// Appends a step run and records its id in execution order.
  WorkflowStepRun addStepRun(String stepId) {
    final stepRun = WorkflowStepRun(stepId: stepId);
    stepRuns[stepId] = stepRun;
    if (!stepOrder.contains(stepId)) {
      stepOrder.add(stepId);
    }
    return stepRun;
  }

  WorkflowStepRun? stepRun(String stepId) => stepRuns[stepId];

  Map<String, dynamic> toJson() => {
        'id': id,
        'workflowId': workflowId,
        'name': name,
        'status': status.name,
        'input': input,
        'output': output,
        'stepRuns': stepRuns.map((k, v) => MapEntry(k, v.toJson())),
        'stepOrder': stepOrder,
        'error': error,
        'durationMs': duration.inMilliseconds,
        'createdAt': createdAt.toIso8601String(),
        'startedAt': startedAt?.toIso8601String(),
        'finishedAt': finishedAt?.toIso8601String(),
        'cancellationRequested': cancellationRequested,
        'completedSteps': completedSteps,
      };

  factory WorkflowRun.fromJson(Map<String, dynamic> json) {
    final stepRunsJson =
        json['stepRuns'] as Map<String, dynamic>? ?? const {};
    return WorkflowRun(
      id: json['id'] as String,
      workflowId: json['workflowId'] as String,
      name: json['name'] as String,
      status: WorkflowRunStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => WorkflowRunStatus.pending,
      ),
      input: json['input'] as Map<String, dynamic>? ?? const {},
      output: json['output'],
      stepRuns: stepRunsJson.map(
        (k, v) => MapEntry(
          k,
          WorkflowStepRun.fromJson(v as Map<String, dynamic>),
        ),
      ),
      stepOrder: (json['stepOrder'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      error: json['error'] as String?,
      duration: Duration(milliseconds: json['durationMs'] as int? ?? 0),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      startedAt: json['startedAt'] != null
          ? DateTime.tryParse(json['startedAt'] as String)
          : null,
      finishedAt: json['finishedAt'] != null
          ? DateTime.tryParse(json['finishedAt'] as String)
          : null,
      cancellationRequested: json['cancellationRequested'] as bool? ?? false,
      completedSteps: json['completedSteps'] as int? ?? 0,
    );
  }
}
