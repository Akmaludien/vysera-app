import 'package:flutter/material.dart';

class VyseraDivider extends StatelessWidget {
  final double height;
  final double thickness;

  const VyseraDivider({
    super.key,
    this.height = 16.0,
    this.thickness = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      thickness: thickness,
      color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
    );
  }
}
