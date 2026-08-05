import 'package:flutter/material.dart';
import '../../../core/services/automation/rule_trigger_service.dart';

class RuleTileCard extends StatelessWidget {
  final AutomationRule rule;
  final ValueChanged<bool>? onToggle;

  const RuleTileCard({
    super.key,
    required this.rule,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(Icons.bolt_rounded, color: theme.colorScheme.primary),
        ),
        title: Text(
          rule.name,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'IF ${rule.triggerEvent.toUpperCase()} ➔ THEN ${rule.actionType.toUpperCase()}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Switch(
          value: rule.isEnabled,
          onChanged: onToggle,
        ),
      ),
    );
  }
}
