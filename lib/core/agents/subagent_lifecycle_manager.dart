enum SubagentStatus { idle, working, paused, error, terminated }

class SubagentState {
  final String agentId;
  final String roleName;
  final SubagentStatus status;
  final String? currentTask;
  final DateTime lastActiveAt;

  const SubagentState({
    required this.agentId,
    required this.roleName,
    this.status = SubagentStatus.idle,
    this.currentTask,
    required this.lastActiveAt,
  });

  SubagentState copyWith({
    SubagentStatus? status,
    String? currentTask,
    DateTime? lastActiveAt,
  }) {
    return SubagentState(
      agentId: agentId,
      roleName: roleName,
      status: status ?? this.status,
      currentTask: currentTask ?? this.currentTask,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}

class SubagentLifecycleManager {
  final Map<String, SubagentState> _agents = {};

  void registerAgent(String agentId, String roleName) {
    _agents[agentId] = SubagentState(
      agentId: agentId,
      roleName: roleName,
      status: SubagentStatus.idle,
      lastActiveAt: DateTime.now(),
    );
  }

  void updateStatus(String agentId, SubagentStatus status, {String? task}) {
    final current = _agents[agentId];
    if (current != null) {
      _agents[agentId] = current.copyWith(
        status: status,
        currentTask: task,
        lastActiveAt: DateTime.now(),
      );
    }
  }

  SubagentState? getAgentState(String agentId) => _agents[agentId];

  List<SubagentState> getAllAgents() => _agents.values.toList();
}
