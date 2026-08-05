import '../tools/hermes_tool_interface.dart';
import 'hermes_plugin.dart';
import 'models/plugin_exception.dart';
import 'models/plugin_manifest.dart';

/// Central, plugin-based tool registry.
///
/// Every HermesTool is discovered exclusively through this registry — nothing
/// outside the plugin subsystem instantiates tools directly. The registry:
///   * owns plugin lifecycle (register / unregister / enable / disable),
///   * exposes the flat list of installed plugins (with manifests),
///   * resolves a tool name to the owning plugin (used by the executor),
///   * exposes the resolved [HermesTool] instances for planning/UI.
class PluginRegistry {
  final Map<String, HermesPlugin> _plugins = {};
  final Map<String, String> _toolToPlugin = {};
  final Map<String, HermesTool> _tools = {};

  /// All registered plugins keyed by plugin id.
  Map<String, HermesPlugin> get plugins => Map.unmodifiable(_plugins);

  /// Installed plugin manifests (snapshot, used by providers/UI).
  List<PluginManifest> get installedPlugins =>
      _plugins.values.map((p) => p.manifest).toList(growable: false);

  /// Registers a plugin and indexes its tools synchronously.
  ///
  /// Throws [PluginAlreadyRegisteredException] when the plugin id is taken.
  /// Async startup work is deferred to [initializeAll].
  void register(HermesPlugin plugin) {
    final id = plugin.manifest.id;
    if (_plugins.containsKey(id)) {
      throw PluginAlreadyRegisteredException(id);
    }

    _plugins[id] = plugin;
    for (final tool in plugin.tools) {
      _tools[tool.name] = tool;
      _toolToPlugin[tool.name] = id;
    }
  }

  /// Runs [HermesPlugin.initialize] on every registered plugin.
  ///
  /// Called once after all builtins are registered (e.g. from the provider
  /// layer). Failures in one plugin do not prevent the others from starting.
  Future<void> initializeAll() async {
    for (final plugin in _plugins.values.toList()) {
      await plugin.initialize();
    }
  }

  /// Removes a plugin and its tools, running [HermesPlugin.dispose].
  Future<void> unregister(String pluginId) async {
    final plugin = _plugins.remove(pluginId);
    if (plugin == null) return;

    for (final tool in plugin.tools) {
      _tools.remove(tool.name);
      _toolToPlugin.remove(tool.name);
    }
    await plugin.dispose();
  }

  /// Enables a plugin (its tools become resolvable).
  void enable(String pluginId) {
    final plugin = _requirePlugin(pluginId);
    _plugins[pluginId] = _withEnabled(plugin, true);
  }

  /// Disables a plugin (its tools become unresolvable).
  void disable(String pluginId) {
    final plugin = _requirePlugin(pluginId);
    _plugins[pluginId] = _withEnabled(plugin, false);
  }

  /// Whether a plugin id is registered and enabled.
  bool isEnabled(String pluginId) {
    final plugin = _plugins[pluginId];
    return plugin != null && plugin.manifest.enabled;
  }

  /// Resolves the plugin that owns [toolName], or null.
  HermesPlugin? pluginForTool(String toolName) {
    final pluginId = _toolToPlugin[toolName];
    if (pluginId == null) return null;
    return _plugins[pluginId];
  }

  /// Returns the registered [HermesTool] by name, or null when missing.
  HermesTool? findTool(String name) => _tools[name];

  /// All tools exposed by all registered plugins.
  List<HermesTool> get allTools => _tools.values.toList(growable: false);

  /// All tool names currently resolvable (from enabled plugins).
  List<String> get enabledToolNames => _tools.keys
      .where((name) {
        final plugin = pluginForTool(name);
        return plugin != null && plugin.manifest.enabled;
      })
      .toList(growable: false);

  HermesPlugin _requirePlugin(String pluginId) {
    final plugin = _plugins[pluginId];
    if (plugin == null) {
      throw PluginNotFoundException(pluginId);
    }
    return plugin;
  }

  HermesPlugin _withEnabled(HermesPlugin plugin, bool enabled) {
    return _WrappedPlugin(plugin, plugin.manifest.copyWith(enabled: enabled));
  }
}

/// Thin wrapper that lets the registry flip the `enabled` flag on a plugin's
/// manifest without mutating the plugin's own manifest (which is immutable).
class _WrappedPlugin extends HermesPlugin {
  final HermesPlugin _inner;
  final PluginManifest _manifest;

  _WrappedPlugin(this._inner, this._manifest);

  @override
  PluginManifest get manifest => _manifest;

  @override
  List<HermesTool> get tools => _inner.tools;

  @override
  Future<void> initialize() => _inner.initialize();

  @override
  Future<void> dispose() => _inner.dispose();
}
