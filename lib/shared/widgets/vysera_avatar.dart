import 'package:flutter/material.dart';

class VyseraAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double radius;

  const VyseraAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';

    return CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.primaryContainer,
      child: Text(
        initials,
        style: TextStyle(
          color: theme.colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }
}
