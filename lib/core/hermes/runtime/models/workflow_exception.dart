/// Base exception for the agent runtime / workflow engine.
class WorkflowException implements Exception {
  final String message;
  const WorkflowException(this.message);

  @override
  String toString() => 'WorkflowException: $message';
}

/// Thrown when a workflow definition cannot be found.
class WorkflowNotFoundException extends WorkflowException {
  const WorkflowNotFoundException(String id)
      : super('Workflow not found: $id');
}

/// Thrown when a run cannot be found.
class WorkflowRunNotFoundException extends WorkflowException {
  const WorkflowRunNotFoundException(String id)
      : super('Workflow run not found: $id');
}

/// Thrown when a workflow step is invalid (unknown action, bad params).
class WorkflowStepException extends WorkflowException {
  const WorkflowStepException(super.message);
}

/// Thrown when a run is already active and cannot be started again.
class WorkflowAlreadyRunningException extends WorkflowException {
  const WorkflowAlreadyRunningException(String id)
      : super('Workflow run already active: $id');
}

/// Thrown when a workflow run is cancelled and can no longer continue.
class WorkflowCancelledException extends WorkflowException {
  const WorkflowCancelledException(super.message);
}

/// Thrown when attempting to resume a run that has no checkpoint.
class WorkflowCheckpointException extends WorkflowException {
  const WorkflowCheckpointException(super.message);
}
