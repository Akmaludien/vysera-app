import '../plugin_runtime.dart';

/// Uninstalls a plugin, removing it from the runtime.
class UninstallPluginUseCase {
  final PluginRuntime runtime;

  /// Invoked after a successful uninstall (used by providers to refresh state).
  void Function()? onChanged;

  UninstallPluginUseCase(this.runtime);

  Future<void> execute(String pluginId) async {
    await runtime.uninstall(pluginId);
    onChanged?.call();
  }
}
