/// Execution context handed to a plugin during lifecycle hooks and tool calls.
///
/// A [PluginContext] gives the plugin access to its own manifest, its runtime
/// metadata, the parent plugin runtime facade (for calling tools on other
/// plugins), and a scoped logger. It is intentionally a lightweight,
/// capability-limited view — plugins never receive the raw registry or
/// manager internals.
class PluginContext {
  /// The plugin's id.
  final String pluginId;

  /// The plugin's manifest (immutable).
  final Object manifest;

  /// Runtime metadata snapshot (mutable state is owned by the manager).
  final Map<String, dynamic> metadata;

  /// Optional parent runtime facade for tool-to-tool calls.
  final dynamic runtime;

  /// A scoped logger sink (may be null in headless environments).
  final void Function(String message)? log;

  const PluginContext({
    required this.pluginId,
    required this.manifest,
    this.metadata = const {},
    this.runtime,
    this.log,
  });

  /// Logs through the scoped sink when available.
  void logInfo(String message) {
    log?.call('[plugin:$pluginId] $message');
  }

  Map<String, dynamic> toJson() => {
        'pluginId': pluginId,
        'manifest': manifest,
        'metadata': metadata,
      };
}
