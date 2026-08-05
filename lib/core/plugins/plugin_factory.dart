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

  /// Builds a plugin instance from [manifest].
  Plugin create(PluginManifest manifest);
}
