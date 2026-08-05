import 'models/plugin_context.dart';
import 'models/plugin_manifest.dart';
import 'plugin_tool.dart';

/// Base class for every runtime plugin.
///
/// A runtime plugin is a stateful unit that:
///   * declares its identity via [manifest],
///   * exposes [tools] that the future Hermes Tool Provider layer will invoke,
///   * implements lifecycle hooks ([onInitialize], [onEnable], [onDisable],
///     [onUnload]) driven by the [PluginManager].
///
/// Plugins are constructed by a [PluginFactory] registered with the
/// [PluginLoader]; they never self-register. The base class provides a default
/// no-op implementation of every lifecycle hook so concrete plugins only
/// override what they need.
abstract class Plugin {
  /// Declarative manifest (identity, capabilities, permissions, deps).
  PluginManifest get manifest;

  /// Tools this plugin contributes. Each tool's [PluginTool.name] should be
  /// unique within the plugin.
  List<PluginTool> get tools => const [];

  /// Stable plugin id (convenience).
  String get id => manifest.id;

  /// Called after the instance is constructed (state → loaded → initialized).
  Future<void> onInitialize(PluginContext context) async {}

  /// Called when the plugin is enabled (state → enabled).
  Future<void> onEnable(PluginContext context) async {}

  /// Called when the plugin is disabled (state → disabled).
  Future<void> onDisable(PluginContext context) async {}

  /// Called when the plugin is unloaded (state → unloaded). Release resources.
  Future<void> onUnload(PluginContext context) async {}

  /// Optional short label shown in listings (defaults to manifest name).
  String get label => manifest.name;
}
