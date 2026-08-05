import 'models/plugin_context.dart';
import 'models/plugin_exception.dart';
import 'models/plugin_lifecycle_state.dart';
import 'models/plugin_manifest.dart';
import 'models/plugin_metadata.dart';
import 'plugin.dart';
import 'plugin_loader.dart';
import 'plugin_registry.dart';

/// Manages the lifecycle and policy of runtime plugins.
///
/// The manager owns:
///   * **Manifest validation** — structural rules (id, version, capabilities,
///     no self-dependency) before install.
///   * **Dependency checking** — a plugin cannot be enabled unless all
///     declared dependencies are installed and enabled.
///   * **Conflict checking** — a plugin cannot be enabled if a conflicting
///     plugin is installed (and enabled).
///   * **Duplicate detection** — installing a plugin id that is already
///     present throws [PluginDuplicateRuntimeException].
///   * **Lifecycle management** — the full state machine:
///     `install → load → initialize → enable ⇄ disable → unload → uninstall`,
///     with every failed transition landing the plugin in `error`.
///
/// The manager drives a [PluginRegistry] (state store) and a [PluginLoader]
/// (instance construction). It is the only component allowed to mutate plugin
/// lifecycle state.
class PluginManager {
  final PluginRegistry registry;
  final PluginLoader loader;

  /// Optional parent runtime facade passed into [PluginContext.runtime]
  /// (e.g. the [PluginRuntime] implementing ToolProvider).
  dynamic runtime;

  PluginManager({
    required this.registry,
    required this.loader,
    this.runtime,
  });

  // ── Validation ───────────────────────────────────────────────────────────

  /// Returns the list of validation issues for [manifest] (empty = valid).
  List<String> validateManifest(PluginManifest manifest) {
    final issues = <String>[];

    final id = manifest.id.trim();
    if (id.isEmpty) {
      issues.add('id must not be empty');
    } else if (!RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9._-]*$').hasMatch(id)) {
      issues.add('id "$id" contains invalid characters');
    }

    if (manifest.name.trim().isEmpty) {
      issues.add('name must not be empty');
    }

    if (!RegExp(r'^\d+\.\d+\.\d+').hasMatch(manifest.version)) {
      issues.add('version "${manifest.version}" is not semver (expected x.y.z)');
    }

    if (manifest.author.trim().isEmpty) {
      issues.add('author must not be empty');
    }

    // No duplicate capability ids.
    final capabilityIds = manifest.capabilities.map((c) => c.id).toList();
    if (capabilityIds.toSet().length != capabilityIds.length) {
      issues.add('capabilities contain duplicate ids');
    }

    // No self-dependency.
    if (manifest.dependencies.contains(manifest.id)) {
      issues.add('plugin must not depend on itself');
    }

    return issues;
  }

  /// Validates [manifest] and throws [PluginManifestValidationException] on
  /// the first issue.
  void validateOrThrow(PluginManifest manifest) {
    final issues = validateManifest(manifest);
    if (issues.isNotEmpty) {
      throw PluginManifestValidationException(manifest.id, issues.join('; '));
    }
  }

  // ── Lifecycle ────────────────────────────────────────────────────────────

  /// Installs a plugin from its manifest (state → installed).
  ///
  /// Validates the manifest and rejects duplicates. Does not load the
  /// instance.
  void install(PluginManifest manifest) {
    validateOrThrow(manifest);
    if (registry.contains(manifest.id)) {
      throw PluginDuplicateRuntimeException(manifest.id);
    }
    registry.register(manifest);
  }

  /// Loads the plugin instance (state → loaded).
  ///
  /// Accepts both `installed` and `unloaded` states (re-load after unload).
  Future<void> load(String pluginId) async {
    final manifest = _requireManifest(pluginId);
    final state = _metadata(pluginId).state;
    if (state != PluginLifecycleState.installed &&
        state != PluginLifecycleState.unloaded) {
      throw PluginStateException(
          pluginId, 'installed|unloaded', state.name);
    }

    final plugin = loader.load(manifest);
    registry.attachInstance(pluginId, plugin);
    _metadata(pluginId)
      ..state = PluginLifecycleState.loaded
      ..loadedAt = DateTime.now()
      ..lastError = null;
  }

  /// Runs `onInitialize` (state → initialized).
  Future<void> initialize(String pluginId) async {
    _requireManifest(pluginId);
    final plugin = _requireInstance(pluginId);
    _expectState(pluginId, PluginLifecycleState.loaded);

    try {
      await _runHook(pluginId, 'initialize',
          () => plugin.onInitialize(_contextFor(pluginId)));
      _metadata(pluginId)
        ..state = PluginLifecycleState.initialized
        ..lastError = null;
    } catch (e) {
      _fail(pluginId, 'initialize', e);
      rethrow;
    }
  }

  /// Enables the plugin (state → enabled).
  ///
  /// Automatically loads and initializes the plugin if it is only installed
  /// or unloaded, and re-initializes if it was disabled. Checks dependencies
  /// and conflicts before enabling.
  Future<void> enable(String pluginId) async {
    final manifest = _requireManifest(pluginId);
    _checkDependencies(manifest);
    _checkConflicts(manifest);

    final state = _metadata(pluginId).state;
    if (state == PluginLifecycleState.installed ||
        state == PluginLifecycleState.unloaded) {
      await load(pluginId);
    }
    final afterLoad = _metadata(pluginId).state;
    if (afterLoad == PluginLifecycleState.loaded) {
      await initialize(pluginId);
    }
    // A disabled plugin is still initialized (instance attached); only an
    // initialized (or disabled) plugin may be enabled.
    final preEnable = _metadata(pluginId).state;
    if (preEnable != PluginLifecycleState.initialized &&
        preEnable != PluginLifecycleState.disabled) {
      throw PluginStateException(
          pluginId, 'initialized|disabled', preEnable.name);
    }

    final plugin = _requireInstance(pluginId);
    try {
      await _runHook(pluginId, 'enable',
          () => plugin.onEnable(_contextFor(pluginId)));
      _metadata(pluginId)
        ..state = PluginLifecycleState.enabled
        ..enabledAt = DateTime.now()
        ..lastError = null;
    } catch (e) {
      _fail(pluginId, 'enable', e);
      rethrow;
    }
  }

  /// Disables the plugin (state → disabled).
  Future<void> disable(String pluginId) async {
    _requireManifest(pluginId);
    final plugin = _requireInstance(pluginId);
    _expectState(pluginId, PluginLifecycleState.enabled);

    try {
      await _runHook(pluginId, 'disable',
          () => plugin.onDisable(_contextFor(pluginId)));
      _metadata(pluginId)
        ..state = PluginLifecycleState.disabled
        ..disabledAt = DateTime.now()
        ..lastError = null;
    } catch (e) {
      _fail(pluginId, 'disable', e);
      rethrow;
    }
  }

  /// Unloads the plugin (state → unloaded). Releases the instance but keeps
  /// the manifest/metadata so it can be re-loaded later.
  Future<void> unload(String pluginId) async {
    _requireManifest(pluginId);
    final plugin = _requireInstance(pluginId);

    try {
      await _runHook(pluginId, 'unload',
          () => plugin.onUnload(_contextFor(pluginId)));
    } catch (e) {
      _fail(pluginId, 'unload', e);
      rethrow;
    }

    registry.detachInstance(pluginId);
    _metadata(pluginId)
      ..state = PluginLifecycleState.unloaded
      ..lastError = null;
  }

  /// Uninstalls the plugin (state → uninstalled). Removes it entirely.
  Future<void> uninstall(String pluginId) async {
    _requireManifest(pluginId);

    final instance = registry.instance(pluginId);
    if (instance != null) {
      try {
        await instance.onUnload(_contextFor(pluginId));
      } catch (e) {
        // Best-effort unload during uninstall; still remove the plugin.
      }
    }

    registry.unregister(pluginId);
  }

  // ── Queries / helpers ────────────────────────────────────────────────────

  /// Whether [pluginId] is installed and enabled.
  bool isEnabled(String pluginId) =>
      registry.metadata(pluginId)?.enabled ?? false;

  /// Whether [pluginId] is installed.
  bool isInstalled(String pluginId) => registry.contains(pluginId);

  /// Current lifecycle state of [pluginId], or null when not installed.
  PluginLifecycleState? stateOf(String pluginId) =>
      registry.metadata(pluginId)?.state;

  PluginManifest _requireManifest(String pluginId) {
    final manifest = registry.manifest(pluginId);
    if (manifest == null) throw PluginNotFoundRuntimeException(pluginId);
    return manifest;
  }

  Plugin _requireInstance(String pluginId) {
    final instance = registry.instance(pluginId);
    if (instance == null) {
      throw PluginStateException(
          pluginId, 'loaded', stateOf(pluginId)?.name ?? 'none');
    }
    return instance;
  }

  PluginMetadata _metadata(String pluginId) {
    final metadata = registry.metadata(pluginId);
    if (metadata == null) throw PluginNotFoundRuntimeException(pluginId);
    return metadata;
  }

  void _expectState(String pluginId, PluginLifecycleState expected) {
    final actual = stateOf(pluginId);
    if (actual != expected) {
      throw PluginStateException(pluginId, expected.name, actual?.name ?? 'none');
    }
  }

  void _checkDependencies(PluginManifest manifest) {
    for (final dep in manifest.dependencies) {
      if (!registry.contains(dep)) {
        throw PluginDependencyException(manifest.id, dep);
      }
      if (!isEnabled(dep)) {
        throw PluginDependencyException(
            manifest.id, '$dep (installed but not enabled)');
      }
    }
  }

  void _checkConflicts(PluginManifest manifest) {
    for (final conflict in manifest.conflicts) {
      if (registry.contains(conflict) && isEnabled(conflict)) {
        throw PluginConflictException(manifest.id, conflict);
      }
    }
  }

  PluginContext _contextFor(String pluginId) {
    final manifest = registry.manifest(pluginId)!;
    final metadata = registry.metadata(pluginId)!;
    return PluginContext(
      pluginId: pluginId,
      manifest: manifest,
      metadata: metadata.toJson(),
      runtime: runtime,
    );
  }

  void _fail(String pluginId, String operation, Object error) {
    _metadata(pluginId)
      ..state = PluginLifecycleState.error
      ..lastError = '$operation failed: $error';
  }

  /// Runs a lifecycle hook, wrapping any thrown error in a
  /// [PluginLifecycleException] so callers get a typed failure.
  Future<void> _runHook(
    String pluginId,
    String operation,
    Future<void> Function() hook,
  ) async {
    try {
      await hook();
    } on PluginLifecycleException {
      rethrow;
    } catch (e) {
      throw PluginLifecycleException(pluginId, operation, e.toString());
    }
  }
}
