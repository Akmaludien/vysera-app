import '../models/agent_message.dart';
import '../service/multi_agent_service.dart';

/// Publishes an inter-agent message.
class SendAgentMessageUseCase {
  final MultiAgentService service;

  SendAgentMessageUseCase(this.service);

  Future<void> execute(AgentMessage message) => service.sendMessage(message);
}
