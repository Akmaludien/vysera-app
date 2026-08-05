/// Lifecycle states of a runtime plugin.
///
/// The [PluginManager] drives transitions through these states:
///
/// ```
/// installed → loaded → initialized → enabled
///                                      ↓ (disable)
///                                    disabled
/// loaded/initialized/enabled/disabled → unloaded → uninstalled
/// ```
///
/// Any failed transition lands the plugin in [error]; the manager can attempt
/// to recover or uninstall it.
enum PluginLifecycleState {
  /// Manifest accepted and registered in the registry, but not yet loaded.
  installed,

  /// Instance constructed from the manifest (loader ran).
  loaded,

  /// `onInitialize` completed (resources acquired).
  initialized,

  /// `onEnable` completed — the plugin is active and its tools are callable.
  enabled,

  /// `onDisable` completed — the plugin is inactive.
  disabled,

  /// `onUnload` completed — instance released, metadata retained.
  unloaded,

  /// Fully removed from the registry.
  uninstalled,

  /// A lifecycle transition failed; the plugin is not usable.
  error,
}
