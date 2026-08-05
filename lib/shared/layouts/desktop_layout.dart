import 'package:flutter/material.dart';

class DesktopLayout extends StatelessWidget {
  final Widget body;
  final Widget? sidebar;
  final Widget? topAppBar;

  const DesktopLayout({
    super.key,
    required this.body,
    this.sidebar,
    this.topAppBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          if (sidebar != null) SizedBox(width: 260.0, child: sidebar!),
          Expanded(
            child: Column(
              children: [
                if (topAppBar != null) topAppBar!,
                Expanded(child: SafeArea(child: body)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
