import 'package:flutter/material.dart';

class VyseraIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final double size;

  const VyseraIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: size, color: color ?? Theme.of(context).colorScheme.onSurface),
      onPressed: onPressed,
      tooltip: tooltip,
    );
  }
}
