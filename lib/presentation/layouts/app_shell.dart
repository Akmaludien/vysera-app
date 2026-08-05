import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/shared.dart';
import '../../core/state/providers/app_providers.dart';
import '../../features/search/dialogs/global_search_dialog.dart';
import '../../features/notifications/providers/notification_providers.dart';
import '../../features/quick_capture/widgets/quick_capture_sheet.dart';

class NavDestinationItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;

  const NavDestinationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
  });
}

class VyseraAppShell extends ConsumerWidget {
  final Widget child;
  final String currentLocation;

  const VyseraAppShell({
    super.key,
    required this.child,
    required this.currentLocation,
  });

  static const List<NavDestinationItem> navItems = [
    NavDestinationItem(
      label: 'Today',
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard,
      route: '/today',
    ),
    NavDestinationItem(
      label: 'Spaces',
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view,
      route: '/spaces',
    ),
    NavDestinationItem(
      label: 'Notes',
      icon: Icons.description_outlined,
      selectedIcon: Icons.description,
      route: '/notes',
    ),
    NavDestinationItem(
      label: 'Tasks',
      icon: Icons.task_alt_outlined,
      selectedIcon: Icons.task_alt,
      route: '/tasks',
    ),
    NavDestinationItem(
      label: 'Calendar',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      route: '/calendar',
    ),
    NavDestinationItem(
      label: 'Files',
      icon: Icons.folder_open_outlined,
      selectedIcon: Icons.folder_open,
      route: '/files',
    ),
    NavDestinationItem(
      label: 'AI Hub',
      icon: Icons.auto_awesome_outlined,
      selectedIcon: Icons.auto_awesome,
      route: '/ai',
    ),
    NavDestinationItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      route: '/settings',
    ),
    NavDestinationItem(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      route: '/profile',
    ),
  ];

  int _calculateSelectedIndex() {
    for (int i = 0; i < navItems.length; i++) {
      if (currentLocation.startsWith(navItems[i].route)) {
        return i;
      }
    }
    return 0;
  }

  void _onNavigate(BuildContext context, String route) {
    if (currentLocation != route) {
      context.go(route);
    }
  }

  void _openQuickCapture(BuildContext context) {
    QuickCaptureSheet.show(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSpace = ref.watch(activeSpaceProvider);
    final notifState = ref.watch(notificationNotifierProvider);
    final selectedIndex = _calculateSelectedIndex();

    // Top App Bar
    final topAppBar = VyseraTopAppBar(
      title: activeSpace != null ? '${activeSpace.icon} ${activeSpace.name}' : 'Vysera Workspace',
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Global Search (Ctrl+K)',
          onPressed: () => GlobalSearchDialog.show(context),
        ),
        const SizedBox(width: 4.0),
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notification Center',
              onPressed: () => context.go('/notifications'),
            ),
            if (notifState.unreadCount > 0)
              Positioned(
                top: 8.0,
                right: 8.0,
                child: Container(
                  padding: const EdgeInsets.all(4.0),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${notifState.unreadCount}',
                    style: const TextStyle(color: Colors.white, fontSize: 10.0, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8.0),
        const VyseraAvatar(
          name: 'Akmal',
          radius: 16.0,
        ),
        const SizedBox(width: 16.0),
      ],
    );

    // Sidebar for Desktop
    final sidebar = VyseraSidebar(
      activeRoute: currentLocation,
      onRouteSelected: (route) => _onNavigate(context, route),
      items: navItems
          .map((item) => VyseraSidebarItem(
                label: item.label,
                icon: item.icon,
                route: item.route,
              ))
          .toList(),
    );

    // Navigation Rail for Tablet
    final navRail = VyseraNavRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) => _onNavigate(context, navItems[index].route),
      destinations: navItems
          .map((item) => NavigationRailDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: Text(item.label),
              ))
          .toList(),
    );

    // Bottom Nav for Mobile
    final bottomNav = VyseraBottomNav(
      currentIndex: selectedIndex < 5 ? selectedIndex : 0,
      onTap: (index) => _onNavigate(context, navItems[index].route),
      items: navItems
          .take(5)
          .map((item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                activeIcon: Icon(item.selectedIcon),
                label: item.label,
              ))
          .toList(),
    );

    // Floating Action Button
    final fab = VyseraQuickCaptureFab(
      onPressed: () => _openQuickCapture(context),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () => GlobalSearchDialog.show(context),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () => GlobalSearchDialog.show(context),
      },
      child: Focus(
        autofocus: true,
        child: ResponsiveShell(
          sidebar: sidebar,
          navRail: navRail,
          topAppBar: topAppBar,
          bottomNav: bottomNav,
          floatingActionButton: fab,
          body: child,
        ),
      ),
    );
  }
}
