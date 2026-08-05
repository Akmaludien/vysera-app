import 'package:flutter/material.dart';

class VyseraTag extends StatelessWidget {
  final String label;
  final VoidCallback? onRemove;

  const VyseraTag({
    super.key,
    required this.label,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '#$label',
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 4.0),
            GestureDetector(
              onTap: onRemove,
              child: Icon(Icons.close, size: 14.0, color: theme.colorScheme.primary),
            ),
          ],
        ],
      ),
    );
  }
}
