import 'package:flutter/material.dart';
import '../../../core/services/automation/rule_trigger_service.dart';
import '../widgets/rule_tile_card.dart';

class WorkflowBuilderScreen extends StatefulWidget {
  const WorkflowBuilderScreen({super.key});

  @override
  State<WorkflowBuilderScreen> createState() => _WorkflowBuilderScreenState();
}

class _WorkflowBuilderScreenState extends State<WorkflowBuilderScreen> {
  final List<AutomationRule> _rules = [
    AutomationRule(id: 'r1', name: 'Auto Tag Notes on Create', triggerEvent: 'on_note_created', actionType: 'auto_tag_keywords'),
    AutomationRule(id: 'r2', name: 'Notify AI Subagent on Task Overdue', triggerEvent: 'on_task_overdue', actionType: 'trigger_subagent'),
    AutomationRule(id: 'r3', name: 'Extract Text on File Uploaded', triggerEvent: 'on_file_uploaded', actionType: 'parse_document_text'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workflow Automation Builder'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _rules.length,
        itemBuilder: (context, index) {
          final rule = _rules[index];
          return RuleTileCard(
            rule: rule,
            onToggle: (val) {
              setState(() {
                _rules[index] = AutomationRule(
                  id: rule.id,
                  name: rule.name,
                  triggerEvent: rule.triggerEvent,
                  actionType: rule.actionType,
                  isEnabled: val,
                );
              });
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Rule'),
      ),
    );
  }
}
