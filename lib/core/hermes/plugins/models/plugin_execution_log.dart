/// Immutable entry appended to the executor's audit trail for every tool
/// invocation (successful or not).
class PluginExecutionLog {
  final String toolName;
  final String pluginId;
  final bool success;
  final String? error;
  final Duration duration;
  final DateTime timestamp;

  /// Sanitized summary of the tool output (kept small to bound memory).
  final String? outputSummary;

  const PluginExecutionLog({
    required this.toolName,
    required this.pluginId,
    required this.success,
    this.error,
    this.duration = Duration.zero,
    required this.timestamp,
    this.outputSummary,
  });

  Map<String, dynamic> toJson() => {
        'toolName': toolName,
        'pluginId': pluginId,
        'success': success,
        'error': error,
        'durationMs': duration.inMilliseconds,
        'timestamp': timestamp.toIso8601String(),
        'outputSummary': outputSummary,
      };
}
