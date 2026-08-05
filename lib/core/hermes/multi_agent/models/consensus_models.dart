import 'agent_response.dart';

/// A conflict detected between agent responses (conflict resolution input).
class AgentConflict {
  /// Conflict id.
  final String id;

  /// The conflicting responses.
  final List<AgentResponse> responses;

  /// Description of the conflict.
  final String description;

  /// Whether the conflict has been resolved.
  bool resolved;

  /// Resolution chosen (agent id or 'compromise').
  String? resolution;

  AgentConflict({
    required this.id,
    required this.responses,
    required this.description,
    this.resolved = false,
    this.resolution,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'responses': responses.map((r) => r.toJson()).toList(),
        'description': description,
        'resolved': resolved,
        'resolution': resolution,
      }..removeWhere((_, v) => v == null);
}

/// Outcome of a consensus attempt among agents.
class ConsensusOutcome {
  /// Whether consensus was reached.
  final bool reached;

  /// The consensus value/data.
  final dynamic value;

  /// The winning agent id (when a single response won).
  final String? winningAgentId;

  /// All responses considered.
  final List<AgentResponse> responses;

  /// Explanation of how consensus was reached.
  final String explanation;

  const ConsensusOutcome({
    required this.reached,
    this.value,
    this.winningAgentId,
    this.responses = const [],
    this.explanation = '',
  });

  Map<String, dynamic> toJson() => {
        'reached': reached,
        'value': value,
        'winningAgentId': winningAgentId,
        'responses': responses.map((r) => r.toJson()).toList(),
        'explanation': explanation,
      }..removeWhere((_, v) => v == null);
}
