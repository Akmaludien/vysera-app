import '../hermes_plugin.dart';
import '../plugin_registry.dart';

/// Registers a plugin into the [PluginRegistry].
///
/// Pure application-layer use case: no UI logic, single responsibility,
/// follows the existing Vysera use case conventions. An optional [onChanged]
/// callback lets the provider layer refresh reactive snapshots.
class RegisterPluginUseCase {
  final PluginRegistry registry;
  final void Function()? onChanged;

  RegisterPluginUseCase(this.registry, {this.onChanged});

  void execute(HermesPlugin plugin) {
    registry.register(plugin);
    onChanged?.call();
  }
}
