import 'dart:async';

import '../conflict/conflict_resolver.dart';
import '../consensus/consensus_engine.dart';
import '../messaging/agent_message_bus.dart';
import '../models/agent_enums.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/collaboration_result.dart';
import '../models/consensus_models.dart';
import '../models/multi_agent_exception.dart';
import '../models/shared_context.dart';
import '../registry/agent_registry.dart';
import '../supervision/execution_supervisor.dart';

/// The multi-agent orchestration engine.
///
/// Owns the full collaboration lifecycle:
///   1. **Route** — decompose a request into delegated tasks by role.
///   2. **Delegate** — assign tasks to agents through the [ExecutionSupervisor].
///   3. **Messaging** — inter-agent messages flow through the [AgentMessageBus].
///   4. **Shared context** — all agents read/write the same [SharedContext].
///   5. **Conflict resolution** — detect and resolve conflicting responses.
///   6. **Consensus** — reach agreement via the configured [ConsensusStrategy].
///   7. **Supervision** — retries, timeouts, failure isolation.
///   8. **Synthesis** — produce a final [CollaborationResult].
///
/// The coordinator is what HermesEngine delegates complex requests to.
class MultiAgentCoordinator {
  final AgentRegistry registry;
  final AgentMessageBus messageBus;
  final ExecutionSupervisor supervisor;
  final ConflictResolver conflictResolver;
  final ConsensusEngine consensusEngine;
  final ConsensusStrategy defaultConsensusStrategy;

  MultiAgentCoordinator({
    required this.registry,
    required this.messageBus,
    required this.supervisor,
    this.conflictResolver = const ConflictResolver(),
    this.consensusEngine = const ConsensusEngine(),
    this.defaultConsensusStrategy = ConsensusStrategy.majority,
  });

  /// Runs a collaboration for [request], delegating across agents.
  ///
  /// [roles] restricts which agent roles participate; when empty, all
  /// registered agents (excluding the coordinator) are eligible.
  Future<CollaborationResult> collaborate({
    required String request,
    List<AgentRole> roles = const [],
    ConsensusStrategy? consensusStrategy,
    Map<String, dynamic> initialFacts = const {},
  }) async {
    final startedAt = DateTime.now();
    final collaborationId = 'collab_${DateTime.now().millisecondsSinceEpoch}';
    final context = SharedContext(
      collaborationId: collaborationId,
      request: request,
      initialFacts: initialFacts,
    );

    final responses = <AgentResponse>[];
    final tasks = <AgentTask>[];
    final eligibleRoles = roles.isEmpty
        ? AgentRole.values
            .where((r) => r != AgentRole.coordinator)
            .toList()
        : roles;

    try {
      // 1. Delegate one task per eligible role.
      for (final role in eligibleRoles) {
        final agent = registry.findFirstByRole(role);
        if (agent == null) continue;

        final task = AgentTask(
          id: 'task_${collaborationId}_${role.name}',
          objective: request,
          input: _roleInput(role, request),
          correlationId: collaborationId,
          priority: TaskPriority.normal,
        );
        tasks.add(task);

        await messageBus.send(
          from: 'coordinator',
          to: agent.id,
          type: 'delegate',
          payload: {'objective': request},
          correlationId: collaborationId,
        );

        final completed = await supervisor.supervise(task, agent.id);
        final response = AgentResponse(
          agentId: agent.id,
          role: role,
          success: completed.status == AgentTaskStatus.completed,
          data: completed.result,
          error: completed.error,
          confidence: completed.confidence,
          correlationId: collaborationId,
        );
        responses.add(response);
        context.recordOutput(agent.id, completed.result);
      }

      // 2. Detect & resolve conflicts among successful responses.
      final conflict = conflictResolver.detectConflict(
        'conflict_$collaborationId',
        responses,
        description: 'Agent responses disagree on the request',
      );
      if (conflict != null) {
        final resolved = conflictResolver.resolve(conflict, context: context);
        context.record('conflict ${resolved.id} resolved=${resolved.resolved} '
            '→ ${resolved.resolution}');
      }

      // 3. Reach consensus on the final answer.
      final strategy = consensusStrategy ?? defaultConsensusStrategy;
      ConsensusOutcome outcome;
      try {
        outcome = consensusEngine.reachConsensus(
          responses,
          strategy: strategy,
          coordinatorDecision: context.get('coordinator_decision'),
        );
      } on MultiAgentException {
        // Graceful degradation: if the primary strategy cannot reach
        // consensus (e.g. heterogeneous agents produce different values),
        // fall back to the coordinator deciding among the responses.
        outcome = consensusEngine.reachConsensus(
          responses,
          strategy: ConsensusStrategy.coordinatorDecides,
          coordinatorDecision: context.get('coordinator_decision'),
        );
        context.record('consensus fell back to coordinatorDecides');
      }
      context.set('consensus', outcome.toJson());
      context.record('consensus reached via ${strategy.name}');

      final answer = _synthesizeAnswer(outcome, responses, context);
      final duration = DateTime.now().difference(startedAt);

      return CollaborationResult(
        id: collaborationId,
        request: request,
        success: true,
        answer: answer,
        responses: responses,
        context: context,
        duration: duration,
        startedAt: startedAt,
      );
    } catch (e) {
      final duration = DateTime.now().difference(startedAt);
      return CollaborationResult(
        id: collaborationId,
        request: request,
        success: false,
        answer: '',
        responses: responses,
        context: context,
        error: e.toString(),
        duration: duration,
        startedAt: startedAt,
      );
    }
  }

  /// Delegates a single task to the agent with [agentId].
  Future<AgentResponse> delegateTask(
    AgentTask task,
    String agentId,
  ) async {
    final agent = registry.require(agentId);
    final completed = await supervisor.supervise(task, agentId);
    return AgentResponse(
      agentId: agent.id,
      role: agent.role,
      success: completed.status == AgentTaskStatus.completed,
      data: completed.result,
      error: completed.error,
      confidence: completed.confidence,
      correlationId: task.correlationId,
    );
  }

  /// Runs a group of tasks in parallel across agents.
  Future<List<AgentResponse>> delegateAll(
    List<AgentTask> tasks,
  ) async {
    final futures = <Future<AgentResponse>>[];
    for (final task in tasks) {
      final agentId = task.assignedAgentId;
      if (agentId == null) continue;
      futures.add(delegateTask(task, agentId));
    }
    return Future.wait(futures);
  }

  Map<String, dynamic> _roleInput(AgentRole role, String request) {
    switch (role) {
      case AgentRole.planner:
        return {'prompt': request};
      case AgentRole.executor:
        // The executor expects a tool; if the request doesn't name one, it
        // returns a helpful acknowledgment. The coordinator's default route
        // uses the planner/executor pair.
        return {'tool': '', 'args': const {}, 'objective': request};
      case AgentRole.researcher:
        return {'query': request};
      case AgentRole.reviewer:
        return {'target': request, 'expectedKeys': const []};
      case AgentRole.memory:
        return {'action': 'save', 'title': 'Collaboration', 'content': request};
      case AgentRole.coordinator:
      case AgentRole.general:
        return {'objective': request};
    }
  }

  String _synthesizeAnswer(
    ConsensusOutcome outcome,
    List<AgentResponse> responses,
    SharedContext context,
  ) {
    if (!outcome.reached) {
      return 'No consensus was reached. Responses: '
          '${responses.map((r) => '${r.agentId}: ${r.data ?? r.error}').join('; ')}';
    }

    final buffer = StringBuffer();
    buffer.writeln('Collaboration complete.');
    buffer.writeln('Consensus (${outcome.explanation}): ${outcome.value}');
    final relevant = responses
        .where((r) => r.success && r.data != null)
        .toList();
    if (relevant.length > 1) {
      buffer.writeln('Contributing agents: ${relevant.map((r) => r.agentId).join(', ')}');
    }
    return buffer.toString().trim();
  }
}
