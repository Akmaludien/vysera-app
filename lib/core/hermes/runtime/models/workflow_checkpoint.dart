import 'workflow_run.dart';

/// A snapshot of a workflow run at a point in time, enabling resume.
///
/// Checkpoints capture the full run state (status, step runs, step order,
/// input, output) so a paused or interrupted run can be resumed from exactly
/// where it left off — no steps are re-executed.
class WorkflowCheckpoint {
  /// Checkpoint id (typically `runId:stepId` or `runId:n`).
  final String id;

  /// Run id this checkpoint belongs to.
  final String runId;

  /// Workflow definition id.
  final String workflowId;

  /// Step id the run will resume FROM (the next step to execute).
  final String resumeFromStepId;

  /// Snapshot of the run at checkpoint time.
  final WorkflowRun snapshot;

  /// When the checkpoint was created.
  final DateTime createdAt;

  WorkflowCheckpoint({
    required this.id,
    required this.runId,
    required this.workflowId,
    required this.resumeFromStepId,
    required this.snapshot,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
  Map<String, dynamic> toJson() => {
        'id': id,
        'runId': runId,
        'workflowId': workflowId,
        'resumeFromStepId': resumeFromStepId,
        'snapshot': snapshot.toJson(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory WorkflowCheckpoint.fromJson(Map<String, dynamic> json) {
    return WorkflowCheckpoint(
      id: json['id'] as String,
      runId: json['runId'] as String,
      workflowId: json['workflowId'] as String,
      resumeFromStepId: json['resumeFromStepId'] as String,
      snapshot: WorkflowRun.fromJson(
        json['snapshot'] as Map<String, dynamic>,
      ),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }
}
