import 'package:flutter/material.dart';

class MobileLayout extends StatelessWidget {
  final Widget body;
  final Widget? topAppBar;
  final Widget? bottomNav;
  final Widget? floatingActionButton;

  const MobileLayout({
    super.key,
    required this.body,
    this.topAppBar,
    this.bottomNav,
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
      body: SafeArea(child: body),
      bottomNavigationBar: bottomNav,
      floatingActionButton: floatingActionButton,
    );
  }
}
