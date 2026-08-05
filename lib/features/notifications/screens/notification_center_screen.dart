import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/notification_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/notification_providers.dart';

class NotificationCenterScreen extends ConsumerWidget {
  const NotificationCenterScreen({super.key});

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.taskDue:
        return Icons.assignment_late_outlined;
      case NotificationType.calendarEvent:
        return Icons.event_outlined;
      case NotificationType.aiSuggestion:
        return Icons.auto_awesome_outlined;
      case NotificationType.system:
        return Icons.settings_system_daydream_outlined;
    }
  }

  VyseraBadgeVariant _getPriorityBadgeVariant(NotificationPriority priority) {
    switch (priority) {
      case NotificationPriority.low:
        return VyseraBadgeVariant.neutral;
      case NotificationPriority.medium:
        return VyseraBadgeVariant.primary;
      case NotificationPriority.high:
        return VyseraBadgeVariant.warning;
      case NotificationPriority.urgent:
        return VyseraBadgeVariant.danger;
    }
  }

  Widget _buildNotificationItemTile(BuildContext context, WidgetRef ref, NotificationEntity notif, bool isSelected) {
    final notifier = ref.read(notificationNotifierProvider.notifier);

    return VyseraCard(
      isBento: false,
      onTap: () => notifier.selectNotification(notif),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10.0),
            decoration: BoxDecoration(
              color: notif.isRead
                  ? Colors.grey.withValues(alpha: 0.15)
                  : Theme.of(context).colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getTypeIcon(notif.type),
              size: 20.0,
              color: notif.isRead ? Colors.grey : Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        notif.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
                          fontSize: 14.0,
                        ),
                      ),
                    ),
                    VyseraBadge(
                      label: notif.priority.name.toUpperCase(),
                      variant: _getPriorityBadgeVariant(notif.priority),
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),
                Text(
                  notif.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8.0),
          VyseraIconButton(
            icon: Icons.close,
            size: 16.0,
            tooltip: 'Dismiss Notification',
            onPressed: () => notifier.dismiss(notif.id),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final notifier = ref.read(notificationNotifierProvider.notifier);
    final isDesktop = Breakpoints.isDesktop(context);

    // Active Space Cascade Listener
    ref.listen(activeSpaceProvider, (prev, next) {
      notifier.loadNotifications();
    });

    if (state.isLoading) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 300.0),
      );
    }

    if (state.error != null) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => notifier.loadNotifications(),
        ),
      );
    }

    final notifs = state.filteredNotifications;
    final selectedNotif = state.selectedNotification;

    // Filter Bar
    Widget filterBar = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          VyseraChip(
            label: 'All (${state.notifications.length})',
            isSelected: state.filter == 'all',
            onTap: () => notifier.setFilter('all'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: 'Unread (${state.unreadCount})',
            isSelected: state.filter == 'unread',
            onTap: () => notifier.setFilter('unread'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: '⚠️ Urgent / High',
            isSelected: state.filter == 'urgent',
            onTap: () => notifier.setFilter('urgent'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: '📋 Tasks',
            isSelected: state.filter == 'taskDue',
            onTap: () => notifier.setFilter('taskDue'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: '📅 Calendar',
            isSelected: state.filter == 'calendarEvent',
            onTap: () => notifier.setFilter('calendarEvent'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: '🤖 AI Suggestions',
            isSelected: state.filter == 'aiSuggestion',
            onTap: () => notifier.setFilter('aiSuggestion'),
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('🔔 Notification Center', style: Theme.of(context).textTheme.headlineLarge),
                        const SizedBox(width: 12.0),
                        if (state.unreadCount > 0)
                          VyseraBadge(label: '${state.unreadCount} UNREAD', variant: VyseraBadgeVariant.danger),
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      activeSpace != null
                          ? 'Notifications in Space: ${activeSpace.icon} ${activeSpace.name}'
                          : 'All Workspace Alerts & Broadcasts',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                VyseraButton(
                  label: 'Dismiss All',
                  icon: Icons.done_all,
                  variant: VyseraButtonVariant.outline,
                  onPressed: () async {
                    await notifier.dismissAll();
                    if (context.mounted) {
                      VyseraToastService.show(context, message: 'All notifications dismissed', type: VyseraToastType.info);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // Filter Bar
            filterBar,
            const SizedBox(height: 20.0),

            // Content: Empty State vs Master-Detail / Single List
            if (notifs.isEmpty)
              VyseraEmptyState(
                icon: Icons.notifications_off_outlined,
                title: 'No Notifications Found',
                description: 'You are all caught up in "${activeSpace?.name ?? 'All Spaces'}".',
              )
            else if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Master List Panel (Left)
                  Expanded(
                    flex: 5,
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: notifs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                      itemBuilder: (context, index) {
                        final notif = notifs[index];
                        final isSelected = selectedNotif?.id == notif.id;
                        return _buildNotificationItemTile(context, ref, notif, isSelected);
                      },
                    ),
                  ),
                  const SizedBox(width: 20.0),

                  // Detail View Panel (Right)
                  Expanded(
                    flex: 7,
                    child: selectedNotif == null
                        ? const VyseraEmptyState(
                            icon: Icons.info_outline,
                            title: 'Select a Notification',
                            description: 'Click on any notification on the left to read full details.',
                          )
                        : VyseraSectionCard(
                            title: selectedNotif.title,
                            subtitle: 'Type: ${selectedNotif.type.name.toUpperCase()} • Priority: ${selectedNotif.priority.name.toUpperCase()}',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    VyseraBadge(
                                      label: selectedNotif.priority.name.toUpperCase(),
                                      variant: _getPriorityBadgeVariant(selectedNotif.priority),
                                    ),
                                    const SizedBox(width: 8.0),
                                    VyseraBadge(
                                      label: selectedNotif.isRead ? 'READ' : 'UNREAD',
                                      variant: selectedNotif.isRead ? VyseraBadgeVariant.neutral : VyseraBadgeVariant.primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16.0),
                                Text(
                                  selectedNotif.message,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 24.0),
                                const VyseraDivider(),
                                const SizedBox(height: 16.0),
                                Row(
                                  children: [
                                    if (!selectedNotif.isRead) ...[
                                      VyseraButton(
                                        label: 'Mark as Read',
                                        icon: Icons.check,
                                        onPressed: () => notifier.markRead(selectedNotif.id),
                                      ),
                                      const SizedBox(width: 8.0),
                                    ],
                                    VyseraButton(
                                      label: 'Dismiss Alert',
                                      variant: VyseraButtonVariant.danger,
                                      onPressed: () => notifier.dismiss(selectedNotif.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: notifs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                itemBuilder: (context, index) {
                  return _buildNotificationItemTile(context, ref, notifs[index], false);
                },
              ),
          ],
        ),
      ),
    );
  }
}
