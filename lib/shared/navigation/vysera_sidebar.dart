import 'package:flutter/material.dart';

class VyseraSidebarItem {
  final String label;
  final IconData icon;
  final String route;

  const VyseraSidebarItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}

class VyseraSidebar extends StatelessWidget {
  final String activeRoute;
  final ValueChanged<String> onRouteSelected;
  final List<VyseraSidebarItem> items;

  const VyseraSidebar({
    super.key,
    required this.activeRoute,
    required this.onRouteSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                const SizedBox(width: 10.0),
                Text('VYSERA', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Divider(height: 1.0),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = activeRoute == item.route;

                return ListTile(
                  leading: Icon(item.icon, color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant),
                  title: Text(
                    item.label,
                    style: TextStyle(
                      color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  onTap: () => onRouteSelected(item.route),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
