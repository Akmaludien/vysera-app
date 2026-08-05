import '../plugin_registry.dart';

/// Enables a previously registered plugin by id.
class EnablePluginUseCase {
  final PluginRegistry registry;
  final void Function()? onChanged;

  EnablePluginUseCase(this.registry, {this.onChanged});

  void execute(String pluginId) {
    registry.enable(pluginId);
    onChanged?.call();
  }
}
