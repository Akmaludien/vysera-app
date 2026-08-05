import 'package:flutter/material.dart';
import '../../../core/services/ai/prompt_templates_engine.dart';

class PromptTemplatePicker extends StatelessWidget {
  final ValueChanged<PromptTemplate> onTemplateSelected;

  const PromptTemplatePicker({
    super.key,
    required this.onTemplateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final engine = PromptTemplatesEngine();
    final templates = engine.getTemplates();
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: templates.map((template) {
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ActionChip(
              avatar: const Icon(Icons.bolt_rounded, size: 14),
              label: Text(template.name),
              onPressed: () => onTemplateSelected(template),
              backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            ),
          );
        }).toList(),
      ),
    );
  }
}
