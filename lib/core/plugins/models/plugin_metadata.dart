import 'plugin_lifecycle_state.dart';

/// Runtime metadata for a plugin, tracked alongside the manifest.
///
/// The manifest is immutable declarative data; the metadata carries the live
/// runtime state: lifecycle state, install/load timestamps, error details, and
/// runtime statistics (call count, last used).
class PluginMetadata {
  /// Plugin id this metadata belongs to.
  final String pluginId;

  /// Current lifecycle state.
  PluginLifecycleState state;

  /// Whether the plugin is currently enabled (true only when state == enabled).
  bool get enabled => state == PluginLifecycleState.enabled;

  /// When the plugin was installed.
  DateTime? installedAt;

  /// When the plugin was last loaded.
  DateTime? loadedAt;

  /// When the plugin was last enabled.
  DateTime? enabledAt;

  /// When the plugin was last disabled.
  DateTime? disabledAt;

  /// Error message from the last failed transition (if any).
  String? lastError;

  /// Number of tool calls dispatched to this plugin.
  int callCount;

  /// When the plugin was last used (tool call).
  DateTime? lastUsedAt;

  /// Free-form extra metadata.
  Map<String, dynamic> extra;

  PluginMetadata({
    required this.pluginId,
    this.state = PluginLifecycleState.installed,
    this.installedAt,
    this.loadedAt,
    this.enabledAt,
    this.disabledAt,
    this.lastError,
    this.callCount = 0,
    this.lastUsedAt,
    this.extra = const {},
  });

  /// Records a tool invocation.
  void recordCall() {
    callCount++;
    lastUsedAt = DateTime.now();
  }

  Map<String, dynamic> toJson() => {
        'pluginId': pluginId,
        'state': state.name,
        'enabled': enabled,
        'installedAt': installedAt?.toIso8601String(),
        'loadedAt': loadedAt?.toIso8601String(),
        'enabledAt': enabledAt?.toIso8601String(),
        'disabledAt': disabledAt?.toIso8601String(),
        'lastError': lastError,
        'callCount': callCount,
        'lastUsedAt': lastUsedAt?.toIso8601String(),
        'extra': extra,
      }..removeWhere((_, v) => v == null);
}
