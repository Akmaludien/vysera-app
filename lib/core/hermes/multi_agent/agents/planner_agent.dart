import '../../planner/hermes_planner.dart';
import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/shared_context.dart';
import 'hermes_agent.dart';

/// Planner agent — decomposes objectives into actionable plans.
///
/// Uses the existing [HermesPlanner] to build an [ExecutionPlan] for a task
/// objective, and publishes the plan into the shared context so the Executor
/// agent can act on it.
class PlannerAgent extends HermesAgent {
  final HermesPlanner planner;

  PlannerAgent({required this.planner})
      : super(AgentDescriptor(
          id: 'planner',
          name: 'Planner Agent',
          role: AgentRole.planner,
          description:
              'Decomposes complex objectives into execution plans and steps.',
          capabilities: const ['planning', 'decomposition', 'workflow'],
        ));

  @override
  Future<AgentResponse> process(
    AgentTask task, {
    SharedContext? context,
  }) {
    return guardBusy(() async {
      final objective = task.objective;
      final plan = planner.createPlan(prompt: objective);

      context?.set('plan_${task.id}', plan.toJson());
      context?.record('planner produced plan with '
          '${plan.executionSteps.length} steps');

      return AgentResponse(
        agentId: id,
        role: role,
        success: true,
        data: plan.toJson(),
        confidence: 0.9,
        correlationId: task.correlationId,
      );
    });
  }
}
