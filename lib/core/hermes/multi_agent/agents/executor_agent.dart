import '../../plugins/plugin_executor.dart';
import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/shared_context.dart';
import 'hermes_agent.dart';

/// Executor agent — executes tool calls and workflow steps.
///
/// Uses the existing [PluginExecutor] to run HermesTools requested in a task.
/// Tool results are written to the shared context for other agents to consume.
class ExecutorAgent extends HermesAgent {
  final PluginExecutor pluginExecutor;

  ExecutorAgent({required this.pluginExecutor})
      : super(AgentDescriptor(
          id: 'executor',
          name: 'Executor Agent',
          role: AgentRole.executor,
          description:
              'Executes Hermes tools and workflow steps via the plugin system.',
          capabilities: const ['execution', 'tools', 'workflow'],
        ));

  @override
  Future<AgentResponse> process(
    AgentTask task, {
    SharedContext? context,
  }) {
    return guardBusy(() async {
      final toolName = task.input['tool'] as String?;
      final args = task.input['args'] as Map<String, dynamic>? ?? const {};

      if (toolName == null || toolName.isEmpty) {
        return AgentResponse(
          agentId: id,
          role: role,
          success: false,
          error: 'Executor agent requires input["tool"]',
          correlationId: task.correlationId,
        );
      }

      final result = await pluginExecutor.execute(toolName, args);
      context?.record('executor ran $toolName -> success=${result.success}');
      if (result.success) {
        context?.set('executor_result_${task.id}', result.data);
        return AgentResponse(
          agentId: id,
          role: role,
          success: true,
          data: result.data,
          confidence: 0.95,
          correlationId: task.correlationId,
        );
      }
      return AgentResponse(
        agentId: id,
        role: role,
        success: false,
        error: result.error,
        confidence: 0.3,
        correlationId: task.correlationId,
      );
    });
  }
}
