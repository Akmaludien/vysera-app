import 'package:flutter/material.dart';

enum VyseraBadgeVariant { primary, success, warning, danger, neutral }

class VyseraBadge extends StatelessWidget {
  final String label;
  final VyseraBadgeVariant variant;

  const VyseraBadge({
    super.key,
    required this.label,
    this.variant = VyseraBadgeVariant.primary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color bg;
    Color fg;

    switch (variant) {
      case VyseraBadgeVariant.primary:
        bg = theme.colorScheme.primaryContainer;
        fg = theme.colorScheme.onPrimaryContainer;
        break;
      case VyseraBadgeVariant.success:
        bg = const Color(0xFFD1FAE5);
        fg = const Color(0xFF065F46);
        break;
      case VyseraBadgeVariant.warning:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFF92400E);
        break;
      case VyseraBadgeVariant.danger:
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFF991B1B);
        break;
      case VyseraBadgeVariant.neutral:
        bg = theme.colorScheme.surfaceContainerHighest;
        fg = theme.colorScheme.onSurfaceVariant;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11.0, fontWeight: FontWeight.bold),
      ),
    );
  }
}
