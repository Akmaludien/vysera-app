import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/agent_message.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/shared_context.dart';

/// Base class for every agent in the multi-agent system.
///
/// An agent has:
///   * a stable [descriptor] (id, role, capabilities, status) — the registry
///     mutates `descriptor.status` to track lifecycle, so the descriptor is a
///     single instance created at construction time,
///   * an [initialize]/[dispose] lifecycle,
///   * the ability to [process] a delegated task and produce an [AgentResponse],
///   * the ability to handle direct messages via [handleMessage].
///
/// Specialized agents (Planner, Executor, Researcher, Reviewer, Memory,
/// Coordinator) extend this base and implement [process] with their domain
/// logic. The rest of the multi-agent system depends on this abstraction only.
abstract class HermesAgent {
  /// Stable agent metadata (single instance, mutable status).
  final AgentDescriptor descriptor;

  HermesAgent(this.descriptor);

  /// Agent role.
  AgentRole get role => descriptor.role;

  /// Agent id.
  String get id => descriptor.id;

  /// Initializes the agent (loads resources). Called on registration.
  Future<void> initialize() async {
    descriptor.status = AgentStatus.ready;
  }

  /// Disposes the agent (releases resources).
  Future<void> dispose() async {
    descriptor.status = AgentStatus.stopped;
  }

  /// Processes a delegated task and returns a response.
  ///
  /// [context] is the shared collaboration context; agents may read facts and
  /// write outputs/decisions to it.
  Future<AgentResponse> process(
    AgentTask task, {
    SharedContext? context,
  });

  /// Handles a direct message (default: no-op; specialized agents override).
  Future<AgentMessage?> handleMessage(AgentMessage message) async => null;

  /// Convenience: marks the agent busy while running [operation].
  Future<T> guardBusy<T>(Future<T> Function() operation) async {
    descriptor.status = AgentStatus.busy;
    try {
      return await operation();
    } finally {
      descriptor.status = AgentStatus.ready;
    }
  }
}
