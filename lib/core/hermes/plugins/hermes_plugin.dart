import '../tools/hermes_tool_interface.dart';
import 'models/plugin_manifest.dart';

/// Base class for every Hermes plugin.
///
/// A plugin bundles:
///   * a declarative [manifest] (id, description, version, permissions, toolNames),
///   * the [tools] it contributes to the [PluginRegistry],
///   * an [initialize] hook for async startup work and a [dispose] hook for
///     releasing resources.
///
/// Builtin plugins live under `plugins/builtin/` and are registered through
/// the provider layer. Future marketplace / MCP plugins will implement the
/// same contract, which keeps the registry and executor agnostic.
abstract class HermesPlugin {
  /// Immutable plugin metadata.
  PluginManifest get manifest;

  /// HermesTools exposed by this plugin. Each tool name must be listed in
  /// [PluginManifest.toolNames] for the registry to index it.
  List<HermesTool> get tools;

  /// Called once by the [PluginRegistry] after registration. Override to
  /// perform async initialization (loading resources, warming caches).
  Future<void> initialize() async {}

  /// Called when the plugin is unregistered or the app is shutting down.
  /// Override to release resources (timers, streams, connections).
  Future<void> dispose() async {}

  /// Convenience helper: the plugin's stable id.
  String get id => manifest.id;

  /// Convenience helper: whether the plugin is currently enabled.
  bool get enabled => manifest.enabled;
}
