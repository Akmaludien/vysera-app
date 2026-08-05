import 'dart:async';

import '../models/agent_enums.dart';
import '../models/agent_task.dart';
import '../models/multi_agent_exception.dart';
import '../registry/agent_registry.dart';

/// Supervises agent task execution.
///
/// The supervisor wraps a single agent task execution with:
///   * **State transitions** — pending → assigned → inProgress → completed /
///     failed / cancelled.
///   * **Retry** — re-dispatches a failed task up to [maxRetries] times
///     (e.g. to another agent of the same role).
///   * **Timeout** — aborts a task that exceeds [timeout].
///   * **Failure isolation** — a failing task is captured as a failed task, not
///     an unhandled exception.
///
/// The coordinator uses the supervisor for every delegated task.
class ExecutionSupervisor {
  final AgentRegistry registry;
  final int maxRetries;
  final Duration timeout;

  ExecutionSupervisor({
    required this.registry,
    this.maxRetries = 1,
    this.timeout = const Duration(seconds: 60),
  });

  /// Executes [task] by dispatching to the agent with [agentId].
  ///
  /// Returns the completed task. On failure, retries up to [maxRetries] times
  /// (re-assigning to the same agent). Marks the task failed when all retries
  /// are exhausted.
  Future<AgentTask> supervise(
    AgentTask task,
    String agentId, {
    Future<void> Function(AgentTask task)? onStart,
    Future<void> Function(AgentTask task)? onComplete,
  }) async {
    task
      ..assignedAgentId = agentId
      ..status = AgentTaskStatus.assigned;
    await onStart?.call(task);

    var attempt = 0;
    while (true) {
      task.status = AgentTaskStatus.inProgress;
      try {
        final agent = registry.require(agentId);
        final response = await agent
            .process(task)
            .timeout(timeout, onTimeout: () {
          throw AgentTaskException('Task "${task.id}" timed out after '
              '${timeout.inSeconds}s');
        });

        task
          ..status = response.success
              ? AgentTaskStatus.completed
              : AgentTaskStatus.failed
          ..result = response.data
          ..error = response.error
          ..confidence = response.confidence
          ..completedAt = DateTime.now();
        await onComplete?.call(task);
        return task;
      } catch (e) {
        attempt++;
        task
          ..error = e.toString()
          ..confidence = 0.0;
        if (attempt > maxRetries) {
          task
            ..status = AgentTaskStatus.failed
            ..completedAt = DateTime.now();
          await onComplete?.call(task);
          return task;
        }
        // Retry (same agent).
        task.status = AgentTaskStatus.assigned;
      }
    }
  }
}
