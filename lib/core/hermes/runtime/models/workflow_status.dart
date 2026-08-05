/// Lifecycle state of a workflow run (the execution state machine).
enum WorkflowRunStatus {
  /// Created but not yet started.
  pending,

  /// Currently executing steps.
  running,

  /// Temporarily paused (e.g. waiting on an external condition or user).
  paused,

  /// All steps completed successfully.
  completed,

  /// At least one step failed (after retries exhausted).
  failed,

  /// Cancelled by user/request before completion.
  cancelled,

  /// Resumed from a checkpoint after being paused/interrupted.
  resumed,
}

/// Lifecycle state of an individual workflow step.
enum WorkflowStepStatus {
  pending,
  inProgress,
  completed,
  failed,
  skipped,
  cancelled,
}

/// Lifecycle state of a task in the task queue.
enum TaskStatus {
  queued,
  running,
  completed,
  failed,
  cancelled,
}
