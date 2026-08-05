import 'agent_response.dart';
import 'shared_context.dart';

/// Aggregated outcome of a multi-agent collaboration.
class CollaborationResult {
  /// Collaboration id.
  final String id;

  /// Original request.
  final String request;

  /// Whether the overall collaboration succeeded.
  final bool success;

  /// Final synthesized answer.
  final String answer;

  /// All agent responses collected.
  final List<AgentResponse> responses;

  /// Shared context at the end.
  final SharedContext context;

  /// Error message when failed.
  final String? error;

  /// Total wall-clock duration.
  final Duration duration;

  /// When the collaboration started.
  final DateTime startedAt;

  CollaborationResult({
    required this.id,
    required this.request,
    required this.success,
    required this.answer,
    this.responses = const [],
    required this.context,
    this.error,
    this.duration = Duration.zero,
    DateTime? startedAt,
  }) : startedAt = startedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'request': request,
        'success': success,
        'answer': answer,
        'responses': responses.map((r) => r.toJson()).toList(),
        'error': error,
        'durationMs': duration.inMilliseconds,
        'startedAt': startedAt.toIso8601String(),
      }..removeWhere((_, v) => v == null);
}
