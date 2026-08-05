import 'dart:async';

import '../agents/hermes_agent.dart';
import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/multi_agent_exception.dart';

/// Registry of agents in the multi-agent system.
///
/// Owns agent lifecycle (register / unregister / initialize / dispose), status
/// tracking, and lookup by id or role. The coordinator resolves agents through
/// this registry exclusively — no agent is instantiated by callers.
class AgentRegistry {
  final Map<String, HermesAgent> _agents = {};
  final StreamController<AgentDescriptor> _events =
      StreamController<AgentDescriptor>.broadcast();

  /// All registered agents keyed by id.
  Map<String, HermesAgent> get agents => Map.unmodifiable(_agents);

  /// All descriptors.
  List<AgentDescriptor> get descriptors =>
      _agents.values.map((a) => a.descriptor).toList(growable: false);

  /// Stream of agent lifecycle events (registered / status change).
  Stream<AgentDescriptor> get events => _events.stream;

  /// Registers and initializes [agent]. Throws when id is taken.
  Future<void> register(HermesAgent agent) async {
    if (_agents.containsKey(agent.id)) {
      throw AgentAlreadyRegisteredException(agent.id);
    }
    _agents[agent.id] = agent;
    await agent.initialize();
    _events.add(agent.descriptor);
  }

  /// Removes an agent, disposing it. Returns true when it existed.
  Future<bool> unregister(String agentId) async {
    final agent = _agents.remove(agentId);
    if (agent == null) return false;
    await agent.dispose();
    _events.add(agent.descriptor);
    return true;
  }

  /// Looks up an agent by id, or null.
  HermesAgent? find(String agentId) => _agents[agentId];

  /// Requires an agent by id, throwing when missing.
  HermesAgent require(String agentId) {
    final agent = _agents[agentId];
    if (agent == null) throw AgentNotFoundException(agentId);
    return agent;
  }

  /// Finds the first agent with [role], or null.
  HermesAgent? findFirstByRole(AgentRole role) {
    for (final agent in _agents.values) {
      if (agent.role == role) return agent;
    }
    return null;
  }

  /// All agents with [role].
  List<HermesAgent> findByRole(AgentRole role) =>
      _agents.values.where((a) => a.role == role).toList(growable: false);

  /// Whether an agent with [agentId] is registered.
  bool contains(String agentId) => _agents.containsKey(agentId);

  /// Whether [agentId] is registered and ready.
  bool isReady(String agentId) =>
      _agents[agentId]?.descriptor.status == AgentStatus.ready;

  /// Marks an agent paused / resumed (lifecycle management).
  void setPaused(String agentId, bool paused) {
    final agent = _agents[agentId];
    if (agent == null) throw AgentNotFoundException(agentId);
    agent.descriptor.status = paused ? AgentStatus.paused : AgentStatus.ready;
    _events.add(agent.descriptor);
  }

  /// Disposes all agents.
  Future<void> disposeAll() async {
    for (final agent in _agents.values.toList()) {
      await agent.dispose();
    }
    _agents.clear();
    await _events.close();
  }
}
