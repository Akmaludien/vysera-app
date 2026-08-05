import 'models/plugin_exception.dart';
import 'models/plugin_lifecycle_state.dart';
import 'models/plugin_manifest.dart';
import 'models/plugin_metadata.dart';
import 'plugin.dart';

/// Registry of runtime plugins.
///
/// The registry is the single source of truth for which plugins are installed
/// and their metadata. It is a plain data store — all validation and lifecycle
/// policy lives in the [PluginManager] (which owns a registry). The registry
/// supports:
///   * register (add metadata + manifest, in `installed` state),
///   * unregister (remove entirely),
///   * lookup by id / by tool name,
///   * list (all, enabled, by state, by capability).
class PluginRegistry {
  final Map<String, PluginManifest> _manifests = {};
  final Map<String, PluginMetadata> _metadata = {};
  final Map<String, Plugin> _instances = {};
  final Map<String, String> _toolToPlugin = {};

  /// All installed plugin ids.
  List<String> get pluginIds => List.unmodifiable(_manifests.keys);

  /// All installed manifests.
  List<PluginManifest> get manifests =>
      List.unmodifiable(_manifests.values);

  /// All metadata.
  List<PluginMetadata> get allMetadata =>
      List.unmodifiable(_metadata.values);

  /// Whether [pluginId] is registered.
  bool contains(String pluginId) => _manifests.containsKey(pluginId);

  /// Registers a manifest (state → installed) with fresh metadata.
  ///
  /// Throws [PluginDuplicateRuntimeException] if the id is already present.
  void register(PluginManifest manifest) {
    if (_manifests.containsKey(manifest.id)) {
      throw PluginDuplicateRuntimeException(manifest.id);
    }
    _manifests[manifest.id] = manifest;
    _metadata[manifest.id] = PluginMetadata(
      pluginId: manifest.id,
      state: PluginLifecycleState.installed,
      installedAt: DateTime.now(),
    );
  }

  /// Attaches the loaded [instance] for [pluginId] and indexes its tools.
  ///
  /// The caller (PluginManager) is responsible for state transitions.
  void attachInstance(String pluginId, Plugin instance) {
    if (!_manifests.containsKey(pluginId)) {
      throw PluginNotFoundRuntimeException(pluginId);
    }
    _instances[pluginId] = instance;
    for (final tool in instance.tools) {
      _toolToPlugin['$pluginId.${tool.name}'] = pluginId;
    }
  }

  /// Detaches the instance for [pluginId] and removes its tool indexes.
  void detachInstance(String pluginId) {
    final instance = _instances.remove(pluginId);
    if (instance == null) return;
    for (final tool in instance.tools) {
      _toolToPlugin.remove('$pluginId.${tool.name}');
    }
  }

  /// The loaded [Plugin] instance for [pluginId], or null.
  Plugin? instance(String pluginId) => _instances[pluginId];

  /// The [PluginManifest] for [pluginId], or null.
  PluginManifest? manifest(String pluginId) => _manifests[pluginId];

  /// The [PluginMetadata] for [pluginId], or null.
  PluginMetadata? metadata(String pluginId) => _metadata[pluginId];

  /// The plugin id that owns [toolName] (runtime name `pluginId.toolName`),
  /// or null.
  String? pluginForTool(String toolName) => _toolToPlugin[toolName];

  /// Removes a plugin entirely (state → uninstalled).
  ///
  /// Returns true when the plugin existed.
  bool unregister(String pluginId) {
    detachInstance(pluginId);
    final removed = _manifests.remove(pluginId) != null;
    _metadata.remove(pluginId);
    return removed;
  }

  /// All manifests whose plugin is currently enabled.
  List<PluginManifest> get enabledManifests => _manifests.values
      .where((m) => _metadata[m.id]?.enabled ?? false)
      .toList(growable: false);

  /// All manifests in [state].
  List<PluginManifest> manifestsInState(PluginLifecycleState state) =>
      _manifests.values
          .where((m) => _metadata[m.id]?.state == state)
          .toList(growable: false);

  /// All manifests that declare [capabilityId] in their capabilities.
  List<PluginManifest> manifestsWithCapability(String capabilityId) =>
      _manifests.values
          .where((m) => m.capabilities.any((c) => c.id == capabilityId))
          .toList(growable: false);
}
