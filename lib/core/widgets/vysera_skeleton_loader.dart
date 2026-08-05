import 'package:flutter/material.dart';

class VyseraSkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const VyseraSkeletonLoader({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
