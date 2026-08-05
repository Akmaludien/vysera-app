import 'package:flutter/material.dart';
import 'breakpoints.dart';

class BentoGridLayout extends StatelessWidget {
  final List<Widget> children;

  const BentoGridLayout({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final int crossAxisCount = Breakpoints.isMobile(context)
        ? 1
        : Breakpoints.isTablet(context)
            ? 2
            : 3;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16.0,
        mainAxisSpacing: 16.0,
        childAspectRatio: 1.2,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}
