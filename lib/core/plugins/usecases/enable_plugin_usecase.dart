import '../plugin_runtime.dart';

/// Enables an installed plugin (loads + initializes first if needed).
class EnablePluginUseCase {
  final PluginRuntime runtime;

  /// Invoked after a successful enable (used by providers to refresh state).
  void Function()? onChanged;

  EnablePluginUseCase(this.runtime);

  Future<void> execute(String pluginId) async {
    await runtime.enable(pluginId);
    onChanged?.call();
  }
}
