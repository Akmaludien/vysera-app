import '../models/agent_enums.dart';
import '../models/agent_response.dart';
import '../models/consensus_models.dart';
import '../models/multi_agent_exception.dart';

/// Reaches consensus among a set of agent responses.
///
/// Implements the [ConsensusStrategy] policies:
///   * **majority** — the data value agreed by >50% of successful responses.
///   * **unanimous** — all successful responses must agree.
///   * **weighted** — each response's confidence acts as a vote weight; the
///     value with the highest total weight wins.
///   * **coordinatorDecides** — the first response (or an injected decision)
///     wins; used when the coordinator arbitrates.
class ConsensusEngine {
  const ConsensusEngine();

  /// Computes consensus over [responses] using [strategy].
  ///
  /// Throws [ConsensusException] when consensus cannot be reached (e.g. no
  /// successful responses, or a tie in majority/weighted).
  ConsensusOutcome reachConsensus(
    List<AgentResponse> responses, {
    ConsensusStrategy strategy = ConsensusStrategy.majority,
    dynamic coordinatorDecision,
  }) {
    final successful = responses.where((r) => r.success).toList();
    if (successful.isEmpty) {
      throw ConsensusException('No successful responses to reach consensus');
    }

    switch (strategy) {
      case ConsensusStrategy.majority:
        return _majority(successful);
      case ConsensusStrategy.unanimous:
        return _unanimous(successful);
      case ConsensusStrategy.weighted:
        return _weighted(successful);
      case ConsensusStrategy.coordinatorDecides:
        return _coordinator(successful, coordinatorDecision);
    }
  }

  ConsensusOutcome _majority(List<AgentResponse> responses) {
    final counts = <String, int>{};
    final byValue = <String, AgentResponse>{};
    for (final response in responses) {
      final value = _valueOf(response);
      counts[value] = (counts[value] ?? 0) + 1;
      byValue.putIfAbsent(value, () => response);
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.first;
    final total = responses.length;
    if (top.value * 2 <= total) {
      throw ConsensusException('No majority consensus (tie)');
    }
    final winner = byValue[top.key]!;
    return ConsensusOutcome(
      reached: true,
      value: winner.data,
      winningAgentId: winner.agentId,
      responses: responses,
      explanation:
          'majority (${top.value}/$total agree on "${top.key}")',
    );
  }

  ConsensusOutcome _unanimous(List<AgentResponse> responses) {
    final firstValue = _valueOf(responses.first);
    final allAgree = responses.every((r) => _valueOf(r) == firstValue);
    if (!allAgree) {
      throw ConsensusException('Unanimous consensus not reached');
    }
    return ConsensusOutcome(
      reached: true,
      value: responses.first.data,
      winningAgentId: responses.first.agentId,
      responses: responses,
      explanation: 'unanimous agreement on "$firstValue"',
    );
  }

  ConsensusOutcome _weighted(List<AgentResponse> responses) {
    final weights = <String, double>{};
    final byValue = <String, AgentResponse>{};
    for (final response in responses) {
      final value = _valueOf(response);
      weights[value] = (weights[value] ?? 0) + response.confidence;
      byValue.putIfAbsent(value, () => response);
    }
    final sorted = weights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.first;
    final second = sorted.length > 1 ? sorted[1].value : 0.0;
    if (second > 0 && (top.value - second).abs() < 0.001) {
      throw ConsensusException('Weighted consensus tie');
    }
    final winner = byValue[top.key]!;
    return ConsensusOutcome(
      reached: true,
      value: winner.data,
      winningAgentId: winner.agentId,
      responses: responses,
      explanation:
          'weighted (${top.value.toStringAsFixed(2)} confidence for "${top.key}")',
    );
  }

  ConsensusOutcome _coordinator(
    List<AgentResponse> responses,
    dynamic coordinatorDecision,
  ) {
    if (coordinatorDecision != null) {
      final matching = responses.where(
        (r) => _valueOf(r) == coordinatorDecision.toString(),
      );
      if (matching.isNotEmpty) {
        final winner = matching.first;
        return ConsensusOutcome(
          reached: true,
          value: winner.data,
          winningAgentId: winner.agentId,
          responses: responses,
          explanation: 'coordinator decision: "$coordinatorDecision"',
        );
      }
    }
    // Default to the first successful response.
    final winner = responses.first;
    return ConsensusOutcome(
      reached: true,
      value: winner.data,
      winningAgentId: winner.agentId,
      responses: responses,
      explanation: 'coordinator decided on ${winner.agentId}',
    );
  }

  String _valueOf(AgentResponse response) {
    final data = response.data;
    if (data == null) return '';
    if (data is Map) {
      // For maps, use the 'value' field if present, else the JSON string.
      final value = data['value'];
      if (value != null) return value.toString();
      return data.toString();
    }
    return data.toString();
  }
}
