import '../plugin_executor.dart';
import '../models/plugin_execution_result.dart';

/// Executes a tool exclusively through the [PluginExecutor].
///
/// This is the only sanctioned entry point for running a HermesTool in the
/// application layer; it keeps permission checking, logging and timing in one
/// place and returns a non-throwing [PluginExecutionResult].
class ExecutePluginToolUseCase {
  final PluginExecutor executor;

  ExecutePluginToolUseCase(this.executor);

  Future<PluginExecutionResult> execute(
    String toolName,
    Map<String, dynamic> args,
  ) {
    return executor.execute(toolName, args);
  }
}
