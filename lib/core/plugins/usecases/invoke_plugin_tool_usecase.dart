import '../plugin_runtime.dart';
import '../plugin_tool.dart';

/// Invokes a namespaced tool (`pluginId.toolName`) on the runtime.
class InvokePluginToolUseCase {
  final PluginRuntime runtime;

  InvokePluginToolUseCase(this.runtime);

  Future<dynamic> execute(String toolName, Map<String, dynamic> args) =>
      runtime.invokeTool(toolName, args);

  List<PluginTool> get tools => runtime.tools;
}
