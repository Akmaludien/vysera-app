import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/agents/ipc/ipc_event_bus.dart';
import 'package:vysera/core/agents/subagent_lifecycle_manager.dart';
import 'package:vysera/core/agents/agent_coordinator.dart';

void main() {
  group('Phase 39 Multi-Agent Coordinator & IPC Event Bus Tests', () {
    late IPCEventBus eventBus;
    late SubagentLifecycleManager lifecycleManager;
    late AgentCoordinator coordinator;

    setUp(() {
      eventBus = IPCEventBus();
      lifecycleManager = SubagentLifecycleManager();
      coordinator = AgentCoordinator(
        eventBus: eventBus,
        lifecycleManager: lifecycleManager,
      );
      expect(coordinator, isNotNull);
    });

    tearDown(() async {
      await eventBus.dispose();
    });

    test('SubagentLifecycleManager registers agents and updates status', () {
      lifecycleManager.registerAgent('agent_qa', 'QA Feature Engineer');
      var state = lifecycleManager.getAgentState('agent_qa');
      expect(state, isNotNull);
      expect(state!.status, equals(SubagentStatus.idle));

      lifecycleManager.updateStatus('agent_qa', SubagentStatus.working, task: 'Running unit test suite');
      state = lifecycleManager.getAgentState('agent_qa');
      expect(state!.status, equals(SubagentStatus.working));
      expect(state.currentTask, equals('Running unit test suite'));
    });

    test('IPCEventBus publishes and filters events by target subscriber', () async {
      final receivedEvents = <IPCEvent>[];
      final subscription = eventBus.listenForTarget('agent_core').listen((event) {
        receivedEvents.add(event);
      });

      eventBus.publish(IPCEvent(
        id: '1',
        senderId: 'coordinator',
        targetId: 'agent_core',
        eventType: 'build_db',
      ));

      eventBus.publish(IPCEvent(
        id: '2',
        senderId: 'coordinator',
        targetId: 'agent_ui',
        eventType: 'render_screen',
      ));

      await Future.delayed(const Duration(milliseconds: 50));
      expect(receivedEvents.length, equals(1));
      expect(receivedEvents.first.id, equals('1'));

      await subscription.cancel();
    });

    test('Concurrency Stress Test: 100 concurrent IPC events dispatches without race conditions', () async {
      lifecycleManager.registerAgent('worker_1', 'Core Platform Engineer');
      var completedCount = 0;

      final subscription = eventBus.stream.listen((event) {
        if (event.eventType == 'stress_test') {
          completedCount++;
        }
      });

      for (var i = 0; i < 100; i++) {
        eventBus.publish(IPCEvent(
          id: 'evt_$i',
          senderId: 'stress_tester',
          targetId: 'worker_1',
          eventType: 'stress_test',
          payload: {'index': i},
        ));
      }

      await Future.delayed(const Duration(milliseconds: 100));
      expect(completedCount, equals(100));

      await subscription.cancel();
    });
  });
}
