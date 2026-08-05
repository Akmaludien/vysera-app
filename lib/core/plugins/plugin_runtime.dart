import 'models/plugin_exception.dart';
import 'models/plugin_lifecycle_state.dart';
import 'models/plugin_manifest.dart';
import 'models/plugin_metadata.dart';
import 'plugin.dart';
import 'plugin_factory.dart';
import 'plugin_loader.dart';
import 'plugin_manager.dart';
import 'plugin_registry.dart';
import 'plugin_tool.dart';
import 'tool_provider.dart';

/// Public facade of the foundational Plugin Runtime.
///
/// The runtime is the single entry point for consumers (providers, use cases,
/// and later Hermes). It composes a [PluginRegistry], [PluginLoader], and
/// [PluginManager], exposes lifecycle operations, and **implements
/// [ToolProvider]** so Hermes can later consume runtime plugins as a tool
/// source without knowing plugin internals.
///
/// Phase 40 scope: local/offline plugins only — no marketplace, no download,
/// no remote repository.
class PluginRuntime implements ToolProvider {
  final PluginRegistry registry;
  final PluginLoader loader;
  late final PluginManager manager;

  PluginRuntime({PluginRegistry? registry, PluginLoader? loader})
      : registry = registry ?? PluginRegistry(),
        loader = loader ?? PluginLoader() {
    manager = PluginManager(registry: this.registry, loader: this.loader);
    manager.runtime = this;
  }

  // ── Factory registration (offline loading) ───────────────────────────────

  /// Registers a [PluginFactory] so manifests can be loaded into instances.
  void registerFactory(PluginFactory factory) => loader.registerFactory(factory);

  bool unregisterFactory(PluginFactory factory) =>
      loader.unregisterFactory(factory);

  bool canLoad(String pluginId, {String? entryPoint}) =>
      loader.canLoad(pluginId, entryPoint: entryPoint);

  // ── Lifecycle (delegated to the manager) ────────────────────────────────

  /// Installs a plugin from its manifest (validates + duplicate-checks).
  void install(PluginManifest manifest) => manager.install(manifest);

  Future<void> load(String pluginId) => manager.load(pluginId);

  Future<void> initialize(String pluginId) => manager.initialize(pluginId);

  Future<void> enable(String pluginId) => manager.enable(pluginId);

  Future<void> disable(String pluginId) => manager.disable(pluginId);

  Future<void> unload(String pluginId) => manager.unload(pluginId);

  Future<void> uninstall(String pluginId) => manager.uninstall(pluginId);

  // ── Queries ──────────────────────────────────────────────────────────────

  bool isInstalled(String pluginId) => manager.isInstalled(pluginId);

  bool isEnabled(String pluginId) => manager.isEnabled(pluginId);

  PluginLifecycleState? stateOf(String pluginId) => manager.stateOf(pluginId);

  PluginManifest? manifest(String pluginId) => registry.manifest(pluginId);

  PluginMetadata? metadata(String pluginId) => registry.metadata(pluginId);

  Plugin? instance(String pluginId) => registry.instance(pluginId);

  /// All installed manifests.
  List<PluginManifest> get installed => registry.manifests;

  /// All enabled manifests.
  List<PluginManifest> get enabled => registry.enabledManifests;

  /// All metadata (for listings / UI).
  List<PluginMetadata> get allMetadata => registry.allMetadata;

  // ── ToolProvider ─────────────────────────────────────────────────────────

  /// All tools from enabled plugins, namespaced as `pluginId.toolName`.
  @override
  List<PluginTool> get tools {
    final result = <PluginTool>[];
    for (final manifest in registry.enabledManifests) {
      final plugin = registry.instance(manifest.id);
      if (plugin == null) continue;
      for (final tool in plugin.tools) {
        result.add(_namespaced(manifest.id, tool));
      }
    }
    return result;
  }

  /// Whether a namespaced tool is available from an enabled plugin.
  @override
  bool hasTool(String toolName) {
    final owner = registry.pluginForTool(toolName);
    if (owner == null) return false;
    return isEnabled(owner);
  }

  /// Invokes a namespaced tool (`pluginId.toolName`) on an enabled plugin.
  @override
  Future<dynamic> invokeTool(String toolName, Map<String, dynamic> args) async {
    final owner = registry.pluginForTool(toolName);
    if (owner == null) {
      throw PluginNotFoundRuntimeException(
          'tool "$toolName" (no owning plugin)');
    }
    if (!isEnabled(owner)) {
      throw PluginStateException(owner, 'enabled', stateOf(owner)?.name ?? 'none');
    }

    final plugin = registry.instance(owner)!;
    // Strip the known owner plugin-id prefix (which may itself contain dots,
    // e.g. `core.echo.echo` → owner `core.echo` → local name `echo`).
    final prefix = '$owner.';
    final localName = toolName.startsWith(prefix)
        ? toolName.substring(prefix.length)
        : toolName;

    PluginTool? tool;
    for (final t in plugin.tools) {
      if (t.name == localName) {
        tool = t;
        break;
      }
    }
    if (tool == null) {
      throw PluginException('Tool "$toolName" not found on plugin "$owner"',
          pluginId: owner);
    }

    registry.metadata(owner)?.recordCall();
    return tool.execute(args);
  }

  // ── Teardown ─────────────────────────────────────────────────────────────

  /// Unloads and uninstalls every plugin, clearing the runtime.
  Future<void> dispose() async {
    final ids = registry.pluginIds.toList();
    for (final id in ids) {
      try {
        await manager.uninstall(id);
      } catch (_) {
        // Best-effort shutdown.
      }
    }
  }

  PluginTool _namespaced(String pluginId, PluginTool tool) => PluginTool(
        name: '$pluginId.${tool.name}',
        description: tool.description,
        parameters: tool.parameters,
        mutates: tool.mutates,
        execute: tool.execute,
      );
}
