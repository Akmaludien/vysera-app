/// Shared context available to all agents in a collaboration.
///
/// Agents read from and write to the shared context to coordinate. It holds:
///   * the original request,
///   * a key-value store of facts/decisions,
///   * collected outputs from each agent,
///   * conversation history (recent inter-agent messages).
///
/// Access is synchronized so concurrent agents see a consistent snapshot.
class SharedContext {
  final String collaborationId;
  final String request;

  final Map<String, dynamic> _facts = {};
  final Map<String, dynamic> _agentOutputs = {};
  final List<String> _history = [];

  SharedContext({
    required this.collaborationId,
    required this.request,
    Map<String, dynamic>? initialFacts,
  }) {
    if (initialFacts != null) {
      _facts.addAll(initialFacts);
    }
  }

  /// Read-only snapshot of all facts.
  Map<String, dynamic> get facts => Map.unmodifiable(_facts);

  /// Read-only snapshot of agent outputs.
  Map<String, dynamic> get agentOutputs => Map.unmodifiable(_agentOutputs);

  /// Recent history lines.
  List<String> get history => List.unmodifiable(_history);

  /// Reads a fact.
  dynamic get(String key) => _facts[key];

  /// Writes a fact (agents share knowledge).
  void set(String key, dynamic value) {
    _facts[key] = value;
    _history.add('[${DateTime.now().toIso8601String()}] set $key');
  }

  /// Records an agent's output.
  void recordOutput(String agentId, dynamic output) {
    _agentOutputs[agentId] = output;
    _history.add('[${DateTime.now().toIso8601String()}] $agentId produced output');
  }

  /// Records a history line (e.g. a decision).
  void record(String line) {
    _history.add('[${DateTime.now().toIso8601String()}] $line');
  }

  /// Merges another context's facts into this one (no overwrite of existing).
  void mergeFrom(SharedContext other) {
    for (final entry in other.facts.entries) {
      _facts.putIfAbsent(entry.key, () => entry.value);
    }
  }

  /// Renders a compact summary for prompts/logs.
  String render() {
    final buffer = StringBuffer();
    buffer.writeln('=== SHARED CONTEXT ($collaborationId) ===');
    buffer.writeln('Request: $request');
    buffer.writeln('Facts:');
    for (final entry in _facts.entries) {
      buffer.writeln('  • ${entry.key} = ${entry.value}');
    }
    buffer.writeln('Agent Outputs:');
    for (final entry in _agentOutputs.entries) {
      buffer.writeln('  • ${entry.key}: ${entry.value}');
    }
    return buffer.toString();
  }
}
