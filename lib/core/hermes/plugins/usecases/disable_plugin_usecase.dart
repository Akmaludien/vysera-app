import '../plugin_registry.dart';

/// Disables a previously registered plugin by id.
class DisablePluginUseCase {
  final PluginRegistry registry;
  final void Function()? onChanged;

  DisablePluginUseCase(this.registry, {this.onChanged});

  void execute(String pluginId) {
    registry.disable(pluginId);
    onChanged?.call();
  }
}
