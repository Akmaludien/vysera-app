import 'ipc/ipc_event_bus.dart';
import 'subagent_lifecycle_manager.dart';

class AgentCoordinator {
  final IPCEventBus eventBus;
  final SubagentLifecycleManager lifecycleManager;

  AgentCoordinator({
    required this.eventBus,
    required this.lifecycleManager,
  });

  /// Dispatch a task payload to a registered subagent via IPC
  void dispatchTask({
    required String targetAgentId,
    required String taskDescription,
    Map<String, dynamic> payload = const {},
  }) {
    lifecycleManager.updateStatus(targetAgentId, SubagentStatus.working, task: taskDescription);

    eventBus.publish(IPCEvent(
      id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'coordinator',
      targetId: targetAgentId,
      eventType: 'task_dispatch',
      payload: {
        'task': taskDescription,
        ...payload,
      },
    ));
  }

  /// Mark subagent work completed
  void notifyTaskCompleted({
    required String agentId,
    required String resultSummary,
  }) {
    lifecycleManager.updateStatus(agentId, SubagentStatus.idle);

    eventBus.publish(IPCEvent(
      id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
      senderId: agentId,
      targetId: 'coordinator',
      eventType: 'task_completed',
      payload: {
        'result': resultSummary,
      },
    ));
  }
}
