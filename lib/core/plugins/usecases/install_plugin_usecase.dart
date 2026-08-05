import '../models/plugin_manifest.dart';
import '../plugin_runtime.dart';

/// Installs a plugin from its manifest into the runtime.
class InstallPluginUseCase {
  final PluginRuntime runtime;

  /// Invoked after a successful install (used by providers to refresh state).
  void Function()? onChanged;

  InstallPluginUseCase(this.runtime);

  void execute(PluginManifest manifest) {
    runtime.install(manifest);
    onChanged?.call();
  }
}
