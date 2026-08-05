import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/shared_context.dart';
import 'hermes_agent.dart';

/// Coordinator agent — the orchestrator of the multi-agent system.
///
/// Unlike specialized agents, the coordinator does not process tasks itself;
/// it delegates to other agents and synthesizes the final answer. The heavy
/// orchestration logic lives in [MultiAgentCoordinator]; this class provides
/// the agent-shaped facade so the coordinator can be registered in the
/// [AgentRegistry] like any other agent.
class CoordinatorAgent extends HermesAgent {
  CoordinatorAgent()
      : super(AgentDescriptor(
          id: 'coordinator',
          name: 'Coordinator Agent',
          role: AgentRole.coordinator,
          description:
              'Orchestrates collaboration across specialized agents.',
          capabilities: const ['orchestration', 'delegation', 'synthesis'],
        ));

  @override
  Future<AgentResponse> process(
    AgentTask task, {
    SharedContext? context,
  }) async {
    // The coordinator is a pass-through: if a task is directly delegated to
    // it, it acknowledges and records the objective.
    context?.record('coordinator acknowledged task "${task.objective}"');
    return AgentResponse(
      agentId: id,
      role: role,
      success: true,
      data: {
        'status': 'coordinated',
        'objective': task.objective,
      },
      confidence: 1.0,
      correlationId: task.correlationId,
    );
  }
}
