import '../models/plugin_manifest.dart';
import '../plugin_runtime.dart';

/// Lists installed plugins (and, optionally, only enabled ones).
class ListPluginsUseCase {
  final PluginRuntime runtime;

  ListPluginsUseCase(this.runtime);

  List<PluginManifest> execute({bool enabledOnly = false}) =>
      enabledOnly ? runtime.enabled : runtime.installed;
}
