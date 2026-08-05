class AutomationRule {
  final String id;
  final String name;
  final String triggerEvent; // e.g. 'on_note_created'
  final String actionType;   // e.g. 'auto_tag'
  final bool isEnabled;

  AutomationRule({
    required this.id,
    required this.name,
    required this.triggerEvent,
    required this.actionType,
    this.isEnabled = true,
  });
}

class RuleTriggerService {
  final List<AutomationRule> _rules = [];

  void addRule(AutomationRule rule) {
    _rules.add(rule);
  }

  List<AutomationRule> getMatchingRules(String triggerEvent) {
    return _rules.where((r) => r.isEnabled && r.triggerEvent == triggerEvent).toList();
  }

  int get activeRulesCount => _rules.where((r) => r.isEnabled).length;
}
