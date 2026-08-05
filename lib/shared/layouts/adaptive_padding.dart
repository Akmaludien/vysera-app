import 'package:flutter/material.dart';
import 'breakpoints.dart';

class AdaptivePadding extends StatelessWidget {
  final Widget child;

  const AdaptivePadding({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final double paddingHorizontal = Breakpoints.isMobile(context)
        ? 16.0
        : Breakpoints.isTablet(context)
            ? 24.0
            : 32.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: paddingHorizontal, vertical: 16.0),
      child: child,
    );
  }
}
