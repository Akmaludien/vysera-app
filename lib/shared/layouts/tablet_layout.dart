import 'package:flutter/material.dart';

class TabletLayout extends StatelessWidget {
  final Widget body;
  final Widget? navRail;
  final Widget? topAppBar;
  final Widget? floatingActionButton;

  const TabletLayout({
    super.key,
    required this.body,
    this.navRail,
    this.topAppBar,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: topAppBar != null
          ? PreferredSize(
              preferredSize: const Size.fromHeight(60.0),
              child: topAppBar!,
            )
          : null,
      body: Row(
        children: [
          if (navRail != null) navRail!,
          Expanded(child: SafeArea(child: body)),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}
