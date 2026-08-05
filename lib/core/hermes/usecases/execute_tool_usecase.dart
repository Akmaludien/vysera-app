import '../plugins/plugin_executor.dart';
import '../plugins/models/plugin_execution_result.dart';

class ExecuteToolUseCase {
  final PluginExecutor executor;

  ExecuteToolUseCase(this.executor);

  Future<PluginExecutionResult> execute(
    String toolName,
    Map<String, dynamic> args,
  ) {
    return executor.execute(toolName, args);
  }
}
