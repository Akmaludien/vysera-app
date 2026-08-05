import '../service/multi_agent_service.dart';

/// Manages agent lifecycle (pause/resume).
class SetAgentLifecycleUseCase {
  final MultiAgentService service;

  SetAgentLifecycleUseCase(this.service);

  void pause(String agentId) => service.setAgentPaused(agentId, true);

  void resume(String agentId) => service.setAgentPaused(agentId, false);
}
