import '../models/workflow_exception.dart';
import '../models/workflow_run.dart';
import '../models/workflow_status.dart';
import '../models/workflow_step_run.dart';

/// The execution state machine for a workflow run.
///
/// Enforces legal state transitions and centralizes the transition rules so
/// the agent loop and background executor both go through one place. States:
///
/// ```
/// pending ──► running ──► completed
///                │  ▲        │
///                ▼  │        ▼
///              paused ◄──► resumed ──► failed / cancelled
/// ```
///
/// All transitions are validated; illegal transitions throw
/// [WorkflowException].
class WorkflowStateMachine {
  /// Applies a transition to [run], throwing on illegal transitions.
  static void transition(WorkflowRun run, WorkflowRunStatus next) {
    final current = run.status;
    if (current == next) return;

    final legal = _legalTransitions[current];
    if (legal == null || !legal.contains(next)) {
      throw WorkflowException(
        'Illegal workflow transition: ${current.name} → ${next.name}',
      );
    }

    run.status = next;
    final now = DateTime.now();
    switch (next) {
      case WorkflowRunStatus.running:
        run.startedAt ??= now;
        break;
      case WorkflowRunStatus.completed:
      case WorkflowRunStatus.failed:
      case WorkflowRunStatus.cancelled:
        run.finishedAt = now;
        run.duration = now.difference(run.startedAt ?? run.createdAt);
        break;
      case WorkflowRunStatus.paused:
      case WorkflowRunStatus.resumed:
      case WorkflowRunStatus.pending:
        break;
    }
  }

  /// Whether [run] can transition to [next].
  static bool canTransition(WorkflowRun run, WorkflowRunStatus next) {
    if (run.status == next) return true;
    final legal = _legalTransitions[run.status];
    return legal?.contains(next) ?? false;
  }

  /// Applies a step status transition (no throw; best-effort for steps).
  static void transitionStep(WorkflowStepRun step, WorkflowStepStatus next) {
    // Steps are simpler: any forward transition is allowed, but we never
    // move a finished step backwards.
    if (step.status == next) return;
    if (_isFinishedStep(step.status) && !_isFinishedStep(next)) return;
    step.status = next;
    final now = DateTime.now();
    switch (next) {
      case WorkflowStepStatus.inProgress:
        step.startedAt ??= now;
        break;
      case WorkflowStepStatus.completed:
      case WorkflowStepStatus.failed:
      case WorkflowStepStatus.cancelled:
        step.finishedAt = now;
        if (step.startedAt != null) {
          step.duration = now.difference(step.startedAt!);
        }
        break;
      case WorkflowStepStatus.pending:
      case WorkflowStepStatus.skipped:
        break;
    }
  }

  static bool _isFinishedStep(WorkflowStepStatus status) =>
      status == WorkflowStepStatus.completed ||
      status == WorkflowStepStatus.failed ||
      status == WorkflowStepStatus.cancelled;

  static const Map<WorkflowRunStatus, Set<WorkflowRunStatus>> _legalTransitions = {
    WorkflowRunStatus.pending: {
      WorkflowRunStatus.running,
      WorkflowRunStatus.cancelled,
    },
    WorkflowRunStatus.running: {
      WorkflowRunStatus.paused,
      WorkflowRunStatus.completed,
      WorkflowRunStatus.failed,
      WorkflowRunStatus.cancelled,
      WorkflowRunStatus.resumed,
    },
    WorkflowRunStatus.paused: {
      WorkflowRunStatus.running,
      WorkflowRunStatus.resumed,
      WorkflowRunStatus.cancelled,
      WorkflowRunStatus.failed,
    },
    WorkflowRunStatus.resumed: {
      WorkflowRunStatus.running,
      WorkflowRunStatus.paused,
      WorkflowRunStatus.completed,
      WorkflowRunStatus.failed,
      WorkflowRunStatus.cancelled,
    },
    WorkflowRunStatus.completed: {},
    WorkflowRunStatus.failed: {},
    WorkflowRunStatus.cancelled: {},
  };
}
