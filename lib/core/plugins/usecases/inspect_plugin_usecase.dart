import '../models/plugin_metadata.dart';
import '../plugin_runtime.dart';

/// Inspects a plugin's runtime metadata (state, timestamps, call count).
class InspectPluginUseCase {
  final PluginRuntime runtime;

  InspectPluginUseCase(this.runtime);

  PluginMetadata? execute(String pluginId) => runtime.metadata(pluginId);
}
