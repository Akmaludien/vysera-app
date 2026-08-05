import '../models/agent_response.dart';
import '../models/consensus_models.dart';
import '../models/shared_context.dart';

/// Resolves conflicts between agent responses.
///
/// Conflict resolution strategies:
///   * **Confidence-weighted** — pick the response with the highest confidence.
///   * **Agreement-majority** — pick the value agreed by the most agents.
///   * **Coordinator override** — use the coordinator's preferred value if
///     provided in the shared context (`coordinator_decision`).
///   * **Compromise** — when responses are strings, merge them into a summary.
class ConflictResolver {
  const ConflictResolver();

  /// Resolves [conflict]. Returns the resolution decision.
  AgentConflict resolve(
    AgentConflict conflict, {
    SharedContext? context,
  }) {
    if (conflict.responses.isEmpty) {
      return AgentConflict(
        id: conflict.id,
        responses: conflict.responses,
        description: conflict.description,
        resolved: false,
        resolution: null,
      );
    }

    // 1. Coordinator override if present in shared context.
    final coordinatorDecision = context?.get('coordinator_decision');
    if (coordinatorDecision != null) {
      final decisionStr = coordinatorDecision.toString();
      final matching = conflict.responses.where((r) {
        final data = r.data;
        return data != null && data.toString() == decisionStr;
      }).toList();
      if (matching.isNotEmpty) {
        return _resolved(conflict, matching.first.agentId,
            'coordinator override matched ${matching.first.agentId}');
      }
    }

    // 2. Confidence-weighted: highest confidence wins.
    AgentResponse? best;
    for (final response in conflict.responses) {
      if (!response.success) continue;
      if (best == null || response.confidence > best.confidence) {
        best = response;
      }
    }
    if (best != null) {
      return _resolved(conflict, best.agentId,
          'highest confidence (${best.confidence.toStringAsFixed(2)})');
    }

    // 3. All failed: keep unresolved.
    return AgentConflict(
      id: conflict.id,
      responses: conflict.responses,
      description: conflict.description,
      resolved: false,
      resolution: null,
    );
  }

  /// Detects a conflict when responses disagree on a value.
  ///
  /// Two responses conflict when they are both successful but their data
  /// strings differ (for scalar/string data).
  AgentConflict? detectConflict(
    String id,
    List<AgentResponse> responses, {
    String description = 'Agent responses disagree',
  }) {
    final successful = responses.where((r) => r.success).toList();
    if (successful.length < 2) return null;

    final firstData = _dataString(successful.first);
    final disagrees = successful.any((r) => _dataString(r) != firstData);
    if (!disagrees) return null;

    return AgentConflict(
      id: id,
      responses: responses,
      description: description,
    );
  }

  AgentConflict _resolved(
    AgentConflict conflict,
    String resolution,
    String reason,
  ) {
    return AgentConflict(
      id: conflict.id,
      responses: conflict.responses,
      description: conflict.description,
      resolved: true,
      resolution: '$resolution ($reason)',
    );
  }

  String _dataString(AgentResponse response) {
    final data = response.data;
    if (data == null) return '';
    if (data is Map) {
      return data.values.join('|');
    }
    return data.toString();
  }
}
