import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/services/automation/rule_trigger_service.dart';
import 'package:vysera/core/services/automation/workflow_engine.dart';
import 'package:vysera/core/services/automation/cron_task_scheduler.dart';

void main() {
  group('Phase 136-145 Automation Engine & Workflow Builder Tests', () {
    late RuleTriggerService ruleService;
    late WorkflowEngine workflowEngine;
    late CronTaskScheduler cronScheduler;

    setUp(() {
      ruleService = RuleTriggerService();
      workflowEngine = WorkflowEngine(ruleService);
      cronScheduler = CronTaskScheduler();
    });

    test('RuleTriggerService registers rules and matches trigger events', () {
      ruleService.addRule(
        AutomationRule(
          id: 'rule_101',
          name: 'Auto Tag Notes',
          triggerEvent: 'on_note_created',
          actionType: 'auto_tag',
        ),
      );

      expect(ruleService.activeRulesCount, equals(1));
      final matches = ruleService.getMatchingRules('on_note_created');
      expect(matches.length, equals(1));
    });

    test('WorkflowEngine dispatches matching events and executes actions', () async {
      ruleService.addRule(
        AutomationRule(
          id: 'rule_202',
          name: 'Subagent Overdue Task Alert',
          triggerEvent: 'on_task_overdue',
          actionType: 'trigger_subagent',
        ),
      );

      final results = await workflowEngine.dispatchEvent('on_task_overdue', {'taskId': 't1'});
      expect(results.length, equals(1));
      expect(results.first.success, equals(true));
    });

    test('CronTaskScheduler registers scheduled cron jobs', () {
      cronScheduler.scheduleTask(
        ScheduledTask(
          id: 'cron_1',
          cronExpression: '0 9 * * *',
          taskName: 'Daily Morning Summary',
        ),
      );

      expect(cronScheduler.activeTasks.length, equals(1));
    });
  });
}
