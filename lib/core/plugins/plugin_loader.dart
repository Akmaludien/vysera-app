import 'models/plugin_exception.dart';
import 'models/plugin_manifest.dart';
import 'plugin.dart';
import 'plugin_factory.dart';

/// Loads plugin instances from manifests using registered factories.
///
/// The loader is the offline construction path of the Plugin Runtime — it
/// never downloads plugins or talks to a remote repository. It resolves a
/// [PluginManifest] to a concrete [Plugin] by looking up a [PluginFactory]
/// bound to the manifest's plugin id or entry point.
class PluginLoader {
  final Map<String, PluginFactory> _factories = {};

  /// Registers [factory] so manifests can be loaded.
  ///
  /// A factory is indexed by its [PluginFactory.pluginId] when set, otherwise
  /// by its [PluginFactory.entryPoint].
  void registerFactory(PluginFactory factory) {
    final key = factory.pluginId ?? factory.entryPoint;
    if (key == null) {
      throw const PluginException(
          'Factory must declare pluginId or entryPoint');
    }
    _factories[key] = factory;
  }

  /// Unregisters a factory by its key.
  bool unregisterFactory(PluginFactory factory) {
    final key = factory.pluginId ?? factory.entryPoint;
    if (key == null) return false;
    return _factories.remove(key) != null;
  }

  /// Whether a factory exists for [pluginId] or [entryPoint].
  bool canLoad(String pluginId, {String? entryPoint}) {
    if (_factories.containsKey(pluginId)) return true;
    if (entryPoint != null && _factories.containsKey(entryPoint)) return true;
    return false;
  }

  /// Builds a [Plugin] for [manifest].
  ///
  /// Throws [PluginLoadException] when no matching factory is registered or
  /// the factory fails.
  Plugin load(PluginManifest manifest) {
    final factory = _resolveFactory(manifest);
    if (factory == null) {
      throw PluginLoadException(
        manifest.id,
        'no factory registered for id="${manifest.id}" '
        'entryPoint="${manifest.entryPoint}"',
      );
    }
    try {
      final plugin = factory.create(manifest);
      if (plugin.manifest.id != manifest.id) {
        throw PluginLoadException(
          manifest.id,
          'factory produced a plugin with mismatched id '
          '"${plugin.manifest.id}"',
        );
      }
      return plugin;
    } on PluginException {
      rethrow;
    } catch (e) {
      throw PluginLoadException(manifest.id, e.toString());
    }
  }

  PluginFactory? _resolveFactory(PluginManifest manifest) {
    final byId = _factories[manifest.id];
    if (byId != null) return byId;
    return _factories[manifest.entryPoint];
  }
}
