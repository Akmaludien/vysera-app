import 'package:flutter/material.dart';
import 'hover_animation.dart';

class AnimatedCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const AnimatedCard({
    super.key,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HoverAnimation(
      child: GestureDetector(
        onTap: onTap,
        child: child,
      ),
    );
  }
}
