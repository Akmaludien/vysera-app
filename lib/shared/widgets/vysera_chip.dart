import 'package:flutter/material.dart';

class VyseraChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const VyseraChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = isSelected ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest;
    final fg = isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap?.call(),
      selectedColor: bg,
      labelStyle: TextStyle(color: fg, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
    );
  }
}
