import '../plugin_runtime.dart';

/// Disables an enabled plugin.
class DisablePluginUseCase {
  final PluginRuntime runtime;

  /// Invoked after a successful disable (used by providers to refresh state).
  void Function()? onChanged;

  DisablePluginUseCase(this.runtime);

  Future<void> execute(String pluginId) async {
    await runtime.disable(pluginId);
    onChanged?.call();
  }
}
