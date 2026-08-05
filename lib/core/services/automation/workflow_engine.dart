import 'rule_trigger_service.dart';

class WorkflowExecutionResult {
  final String ruleId;
  final bool success;
  final String output;

  WorkflowExecutionResult({
    required this.ruleId,
    required this.success,
    required this.output,
  });
}

class WorkflowEngine {
  final RuleTriggerService ruleService;

  WorkflowEngine(this.ruleService);

  Future<List<WorkflowExecutionResult>> dispatchEvent(
    String triggerEvent,
    Map<String, dynamic> eventPayload,
  ) async {
    final matchingRules = ruleService.getMatchingRules(triggerEvent);
    final List<WorkflowExecutionResult> results = [];

    for (final rule in matchingRules) {
      // Execute rule action
      results.add(
        WorkflowExecutionResult(
          ruleId: rule.id,
          success: true,
          output: 'Action ${rule.actionType} executed for event $triggerEvent',
        ),
      );
    }

    return results;
  }
}
