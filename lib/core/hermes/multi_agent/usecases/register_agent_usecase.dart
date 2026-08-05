import '../agents/hermes_agent.dart';
import '../service/multi_agent_service.dart';

/// Registers an agent into the multi-agent registry.
class RegisterAgentUseCase {
  final MultiAgentService service;

  RegisterAgentUseCase(this.service);

  Future<void> execute(HermesAgent agent) => service.registerAgent(agent);
}
