import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/hermes_core_providers.dart';
import '../../plugins/providers/plugin_providers.dart';
import '../../knowledge/providers/knowledge_graph_providers.dart';
import '../../memory/providers/hermes_memory_providers.dart';
import '../agents/coordinator_agent.dart';
import '../agents/executor_agent.dart';
import '../agents/memory_agent.dart';
import '../agents/planner_agent.dart';
import '../agents/researcher_agent.dart';
import '../agents/reviewer_agent.dart';
import '../conflict/conflict_resolver.dart';
import '../consensus/consensus_engine.dart';
import '../coordinator/multi_agent_coordinator.dart';
import '../messaging/agent_message_bus.dart';
import '../models/agent_descriptor.dart';
import '../registry/agent_registry.dart';
import '../service/multi_agent_service.dart';
import '../supervision/execution_supervisor.dart';
import '../usecases/collaborate_usecase.dart';
import '../usecases/delegate_agent_task_usecase.dart';
import '../usecases/list_agents_usecase.dart';
import '../usecases/register_agent_usecase.dart';
import '../usecases/send_agent_message_usecase.dart';
import '../usecases/set_agent_lifecycle_usecase.dart';

/// The agent registry — owns agent lifecycle and lookup.
final agentRegistryProvider = Provider<AgentRegistry>((ref) {
  return AgentRegistry();
});

/// Inter-agent message bus.
final agentMessageBusProvider = Provider<AgentMessageBus>((ref) {
  return AgentMessageBus(ref.watch(agentRegistryProvider));
});

/// Supervises agent task execution (retries, timeout, isolation).
final executionSupervisorProvider = Provider<ExecutionSupervisor>((ref) {
  return ExecutionSupervisor(registry: ref.watch(agentRegistryProvider));
});

/// Conflict resolution between agent responses.
final conflictResolverProvider = Provider<ConflictResolver>((ref) {
  return const ConflictResolver();
});

/// Consensus engine.
final consensusEngineProvider = Provider<ConsensusEngine>((ref) {
  return const ConsensusEngine();
});

/// The multi-agent orchestration engine.
final multiAgentCoordinatorProvider = Provider<MultiAgentCoordinator>((ref) {
  return MultiAgentCoordinator(
    registry: ref.watch(agentRegistryProvider),
    messageBus: ref.watch(agentMessageBusProvider),
    supervisor: ref.watch(executionSupervisorProvider),
    conflictResolver: ref.watch(conflictResolverProvider),
    consensusEngine: ref.watch(consensusEngineProvider),
  );
});

/// Registers the six built-in agents (coordinator + specialized).
///
/// Kept as a top-level helper so the provider stays declarative and the same
/// registration path can be reused by tests.
Future<void> registerBuiltinAgents(MultiAgentService service, Ref ref) async {
  await service.registerAgent(CoordinatorAgent());
  await service.registerAgent(PlannerAgent(
    planner: ref.watch(hermesPlannerProvider),
  ));
  await service.registerAgent(ExecutorAgent(
    pluginExecutor: ref.watch(pluginExecutorProvider),
  ));
  await service.registerAgent(ResearcherAgent(
    knowledgeGraphService: ref.watch(knowledgeGraphServiceProvider),
    memoryStore: ref.watch(memoryStoreProvider),
  ));
  await service.registerAgent(ReviewerAgent());
  await service.registerAgent(MemoryAgent(
    memoryStore: ref.watch(memoryStoreProvider),
  ));
}

/// Facade over the multi-agent subsystem.
final multiAgentServiceProvider = FutureProvider<MultiAgentService>((ref) async {
  final service = MultiAgentService(
    registry: ref.watch(agentRegistryProvider),
    messageBus: ref.watch(agentMessageBusProvider),
    coordinator: ref.watch(multiAgentCoordinatorProvider),
  );
  await registerBuiltinAgents(service, ref);
  ref.onDispose(service.dispose);
  return service;
});

/// Reactive list of registered agent descriptors.
final agentsProvider = NotifierProvider<AgentsNotifier, List<AgentDescriptor>>(
  AgentsNotifier.new,
);

class AgentsNotifier extends Notifier<List<AgentDescriptor>> {
  @override
  List<AgentDescriptor> build() {
    return ref.watch(agentRegistryProvider).descriptors;
  }

  void refresh() {
    state = ref.read(agentRegistryProvider).descriptors;
  }
}

// --- Use case providers ---
final registerAgentUseCaseProvider = Provider<RegisterAgentUseCase>((ref) {
  return RegisterAgentUseCase(ref.watch(multiAgentServiceProvider).value!);
});

final listAgentsUseCaseProvider = Provider<ListAgentsUseCase>((ref) {
  return ListAgentsUseCase(ref.watch(multiAgentServiceProvider).value!);
});

final delegateAgentTaskUseCaseProvider = Provider<DelegateAgentTaskUseCase>((ref) {
  return DelegateAgentTaskUseCase(ref.watch(multiAgentServiceProvider).value!);
});

final collaborateUseCaseProvider = Provider<CollaborateUseCase>((ref) {
  return CollaborateUseCase(ref.watch(multiAgentServiceProvider).value!);
});

final sendAgentMessageUseCaseProvider = Provider<SendAgentMessageUseCase>((ref) {
  return SendAgentMessageUseCase(ref.watch(multiAgentServiceProvider).value!);
});

final setAgentLifecycleUseCaseProvider = Provider<SetAgentLifecycleUseCase>((ref) {
  return SetAgentLifecycleUseCase(ref.watch(multiAgentServiceProvider).value!);
});
