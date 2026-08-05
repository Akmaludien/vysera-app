import 'package:flutter/material.dart';
import 'breakpoints.dart';
import 'mobile_layout.dart';
import 'tablet_layout.dart';
import 'desktop_layout.dart';

class ResponsiveShell extends StatelessWidget {
  final Widget body;
  final Widget? sidebar;
  final Widget? topAppBar;
  final Widget? bottomNav;
  final Widget? navRail;
  final Widget? floatingActionButton;

  const ResponsiveShell({
    super.key,
    required this.body,
    this.sidebar,
    this.topAppBar,
    this.bottomNav,
    this.navRail,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isMobile(context)) {
      return MobileLayout(
        body: body,
        topAppBar: topAppBar,
        bottomNav: bottomNav,
        floatingActionButton: floatingActionButton,
      );
    } else if (Breakpoints.isTablet(context)) {
      return TabletLayout(
        body: body,
        navRail: navRail ?? sidebar,
        topAppBar: topAppBar,
        floatingActionButton: floatingActionButton,
      );
    } else {
      return DesktopLayout(
        body: body,
        sidebar: sidebar,
        topAppBar: topAppBar,
      );
    }
  }
}
