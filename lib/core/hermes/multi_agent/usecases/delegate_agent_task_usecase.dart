import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../service/multi_agent_service.dart';

/// Delegates a single task to a specific agent.
class DelegateAgentTaskUseCase {
  final MultiAgentService service;

  DelegateAgentTaskUseCase(this.service);

  Future<AgentResponse> execute(AgentTask task, String agentId) =>
      service.delegate(task, agentId);
}
