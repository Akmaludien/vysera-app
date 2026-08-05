import '../agents/hermes_agent.dart';
import '../coordinator/multi_agent_coordinator.dart';
import '../messaging/agent_message_bus.dart';
import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/agent_message.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/collaboration_result.dart';
import '../models/consensus_models.dart';
import '../models/shared_context.dart';
import '../registry/agent_registry.dart';

/// Facade over the multi-agent subsystem.
///
/// Higher layers (providers, use cases, Hermes engine) depend on this facade,
/// never on the internal registry/coordinator/bus directly. It exposes:
///   * agent lifecycle (register/unregister, status, pause),
///   * delegation (single task, parallel batch),
///   * collaboration (orchestrated multi-agent request),
///   * messaging (publish/send/broadcast, log),
///   * consensus & conflict primitives.
class MultiAgentService {
  final AgentRegistry registry;
  final AgentMessageBus messageBus;
  final MultiAgentCoordinator coordinator;

  MultiAgentService({
    required this.registry,
    required this.messageBus,
    required this.coordinator,
  });

  // --- Agent lifecycle ---

  Future<void> registerAgent(HermesAgent agent) => registry.register(agent);

  Future<bool> unregisterAgent(String agentId) =>
      registry.unregister(agentId);

  List<AgentDescriptor> get agents => registry.descriptors;

  AgentDescriptor? agent(String agentId) => registry.find(agentId)?.descriptor;

  HermesAgent? agentInstance(String agentId) => registry.find(agentId);

  void setAgentPaused(String agentId, bool paused) =>
      registry.setPaused(agentId, paused);

  bool isReady(String agentId) => registry.isReady(agentId);

  // --- Delegation ---

  Future<AgentResponse> delegate(
    AgentTask task,
    String agentId,
  ) =>
      coordinator.delegateTask(task, agentId);

  Future<List<AgentResponse>> delegateAll(List<AgentTask> tasks) =>
      coordinator.delegateAll(tasks);

  // --- Collaboration ---

  Future<CollaborationResult> collaborate({
    required String request,
    List<AgentRole> roles = const [],
    ConsensusStrategy? consensusStrategy,
    Map<String, dynamic> initialFacts = const {},
  }) =>
      coordinator.collaborate(
        request: request,
        roles: roles,
        consensusStrategy: consensusStrategy,
        initialFacts: initialFacts,
      );

  // --- Messaging ---

  Future<void> sendMessage(AgentMessage message) =>
      messageBus.publish(message);

  List<AgentMessage> get messageLog => messageBus.messageLog;

  // --- Context & consensus helpers ---

  SharedContext createContext({
    required String request,
    Map<String, dynamic> initialFacts = const {},
  }) =>
      SharedContext(
        collaborationId: 'ctx_${DateTime.now().millisecondsSinceEpoch}',
        request: request,
        initialFacts: initialFacts,
      );

  ConsensusOutcome reachConsensus(
    List<AgentResponse> responses, {
    ConsensusStrategy strategy = ConsensusStrategy.majority,
    dynamic coordinatorDecision,
  }) =>
      coordinator.consensusEngine.reachConsensus(
        responses,
        strategy: strategy,
        coordinatorDecision: coordinatorDecision,
      );

  Future<void> dispose() async {
    await messageBus.dispose();
    await registry.disposeAll();
  }
}
