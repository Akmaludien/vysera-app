import 'agent_enums.dart';

/// Declarative metadata describing a registered agent.
class AgentDescriptor {
  /// Stable unique agent id (e.g. `planner`, `executor`).
  final String id;

  /// Human-readable name.
  final String name;

  /// Agent role (specialization).
  final AgentRole role;

  /// Short description of capabilities.
  final String description;

  /// Capabilities the agent advertises (free-form strings, e.g. `tools`,
  /// `research`, `review`).
  final List<String> capabilities;

  /// Current lifecycle status.
  AgentStatus status;

  /// Number of tasks the agent has completed.
  int completedTasks;

  /// When the agent was registered.
  final DateTime registeredAt;

  AgentDescriptor({
    required this.id,
    required this.name,
    required this.role,
    required this.description,
    this.capabilities = const [],
    this.status = AgentStatus.idle,
    this.completedTasks = 0,
    DateTime? registeredAt,
  }) : registeredAt = registeredAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role.name,
        'description': description,
        'capabilities': capabilities,
        'status': status.name,
        'completedTasks': completedTasks,
        'registeredAt': registeredAt.toIso8601String(),
      };
}
