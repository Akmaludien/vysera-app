import 'package:flutter/material.dart';

class VyseraProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final double height;

  const VyseraProgressBar({
    super.key,
    required this.value,
    this.height = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
      ),
    );
  }
}
