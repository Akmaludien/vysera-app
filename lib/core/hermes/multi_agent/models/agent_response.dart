import 'agent_enums.dart';

/// The outcome of an agent processing a task.
class AgentResponse {
  /// Agent id that produced the response.
  final String agentId;

  /// Agent role.
  final AgentRole role;

  /// Whether the task completed successfully.
  final bool success;

  /// Response payload (text, map, or structured data).
  final dynamic data;

  /// Error message when unsuccessful.
  final String? error;

  /// Confidence (0..1).
  final double confidence;

  /// When the response was produced.
  final DateTime timestamp;

  /// Correlation id of the originating task/message.
  final String? correlationId;

  AgentResponse({
    required this.agentId,
    required this.role,
    required this.success,
    this.data,
    this.error,
    this.confidence = 1.0,
    DateTime? timestamp,
    this.correlationId,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'agentId': agentId,
        'role': role.name,
        'success': success,
        'data': data,
        'error': error,
        'confidence': confidence,
        'timestamp': timestamp.toIso8601String(),
        'correlationId': correlationId,
      }..removeWhere((_, v) => v == null);
}
