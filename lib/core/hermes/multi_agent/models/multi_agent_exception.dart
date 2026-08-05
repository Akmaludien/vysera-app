/// Exception base for the multi-agent subsystem.
class MultiAgentException implements Exception {
  final String message;
  const MultiAgentException(this.message);

  @override
  String toString() => 'MultiAgentException: $message';
}

/// Thrown when an agent id is not registered.
class AgentNotFoundException extends MultiAgentException {
  const AgentNotFoundException(String id) : super('Agent not found: $id');
}

/// Thrown when an agent is already registered.
class AgentAlreadyRegisteredException extends MultiAgentException {
  const AgentAlreadyRegisteredException(String id)
      : super('Agent already registered: $id');
}

/// Thrown when an agent is not in a state to accept a task.
class AgentNotReadyException extends MultiAgentException {
  const AgentNotReadyException(super.message);
}

/// Thrown when a delegated task cannot be completed.
class AgentTaskException extends MultiAgentException {
  const AgentTaskException(super.message);
}

/// Thrown when consensus cannot be reached.
class ConsensusException extends MultiAgentException {
  const ConsensusException(super.message);
}
