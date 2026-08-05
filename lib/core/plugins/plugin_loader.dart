import '../contracts/plugin_contract.dart';
import 'plugin_lifecycle_manager.dart';
import 'isolate_plugin_sandbox.dart';

class PluginLoader {
  final PluginLifecycleManager lifecycleManager;
  final IsolatePluginSandbox sandbox;
  final Map<String, IPlugin> _loadedPlugins = {};

  PluginLoader({
    required this.lifecycleManager,
    required this.sandbox,
  });

  Future<void> registerAndEnable(IPlugin plugin) async {
    final metadata = PluginMetadata(
      id: plugin.id,
      name: plugin.name,
      version: plugin.version,
      description: plugin.description,
      status: PluginStatus.registered,
    );
    lifecycleManager.register(metadata);

    try {
      await plugin.onEnable();
      _loadedPlugins[plugin.id] = plugin;
      lifecycleManager.setStatus(plugin.id, PluginStatus.active);
    } catch (e) {
      lifecycleManager.setStatus(plugin.id, PluginStatus.error, error: e.toString());
    }
  }

  Future<void> disablePlugin(String pluginId) async {
    final plugin = _loadedPlugins[pluginId];
    if (plugin != null) {
      try {
        await plugin.onDisable();
        _loadedPlugins.remove(pluginId);
        lifecycleManager.setStatus(pluginId, PluginStatus.disabled);
      } catch (e) {
        lifecycleManager.setStatus(pluginId, PluginStatus.error, error: e.toString());
      }
    }
  }

  Future<Map<String, dynamic>> executeAction(String pluginId, String action, Map<String, dynamic> payload) async {
    final plugin = _loadedPlugins[pluginId];
    if (plugin == null) {
      return {
        'success': false,
        'error': 'Plugin $pluginId is not loaded or disabled',
      };
    }
    return sandbox.executeSandboxed(plugin: plugin, action: action, payload: payload);
  }
}
