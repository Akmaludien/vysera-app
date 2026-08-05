import '../models/agent_descriptor.dart';
import '../service/multi_agent_service.dart';

/// Lists all registered agents.
class ListAgentsUseCase {
  final MultiAgentService service;

  ListAgentsUseCase(this.service);

  List<AgentDescriptor> execute() => service.agents;
}
