import 'models/plugin_manifest.dart';
import 'plugin.dart';

/// Constructs a [Plugin] instance from a [PluginManifest].
///
/// Factories are the mechanism the [PluginLoader] uses to instantiate plugins
/// offline (no marketplace / remote repository). A factory may be bound to a
/// specific plugin id, or be a generic factory keyed by
/// [PluginManifest.entryPoint]. Registering a factory for a plugin id enables
/// that plugin to be loaded from a manifest.
abstract class PluginFactory {
  /// The plugin id this factory produces, or null for generic factories.
  String? get pluginId;

  /// The entry point key this factory handles (for generic factories), or
  /// null when bound to a specific [pluginId].
  String? get entryPoint;

  /// Whether this factory can build a plugin for [pluginId] / [entryPoint].
  ///
  /// A factory bound to a specific [pluginId] matches that id exactly. A
  /// generic factory (null [pluginId]) matches when [entryPoint] is null or
  /// equals this factory's [entryPoint].
  bool supports(String pluginId, {String? entryPoint}) {
    final boundId = this.pluginId;
    if (boundId != null) {
      return boundId == pluginId;
    }
    if (entryPoint == null) return true;
    return this.entryPoint == entryPoint;
  }

  /// Builds a plugin instance from [manifest].
  Plugin create(PluginManifest manifest);
}
