/// Outcome of a single tool execution performed by the [PluginExecutor].
///
/// The executor never throws for tool failures: it captures the outcome in
/// this value object (isolated error handling), so callers can inspect
/// `success`, `errorType` and `error` without try/catch.
class PluginExecutionResult {
  /// Name of the tool that was invoked.
  final String toolName;

  /// Id of the plugin that owns the tool (null when the tool is unknown).
  final String? pluginId;

  /// Whether the tool completed successfully.
  final bool success;

  /// Payload returned by the tool when successful.
  final dynamic data;

  /// Human readable error message when unsuccessful.
  final String? error;

  /// Machine readable failure classification.
  final PluginExecutionErrorType errorType;

  /// Wall-clock time spent executing the tool.
  final Duration duration;

  /// When the execution happened.
  final DateTime timestamp;

  const PluginExecutionResult({
    required this.toolName,
    this.pluginId,
    required this.success,
    this.data,
    this.error,
    this.errorType = PluginExecutionErrorType.none,
    this.duration = Duration.zero,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'toolName': toolName,
        'pluginId': pluginId,
        'success': success,
        'data': data,
        'error': error,
        'errorType': errorType.name,
        'durationMs': duration.inMilliseconds,
        'timestamp': timestamp.toIso8601String(),
      };
}

/// Classification of a plugin tool execution failure.
enum PluginExecutionErrorType {
  /// No error (successful execution).
  none,

  /// The requested tool does not exist in any registered plugin.
  toolNotFound,

  /// The owning plugin is registered but currently disabled.
  pluginDisabled,

  /// The owning plugin lacks the permission required by the tool.
  permissionDenied,

  /// The tool threw an exception while executing.
  executionFailed,
}
