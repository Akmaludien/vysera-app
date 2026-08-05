import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/activity_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/activity_providers.dart';

class ActivityTimelineScreen extends ConsumerWidget {
  const ActivityTimelineScreen({super.key});

  IconData _getTargetIcon(ActivityTargetType type) {
    switch (type) {
      case ActivityTargetType.space:
        return Icons.grid_view;
      case ActivityTargetType.task:
        return Icons.task_alt;
      case ActivityTargetType.note:
        return Icons.description;
      case ActivityTargetType.file:
        return Icons.folder_open;
      case ActivityTargetType.calendar:
        return Icons.calendar_month;
      case ActivityTargetType.ai:
        return Icons.auto_awesome;
    }
  }

  VyseraBadgeVariant _getActivityTypeBadgeVariant(ActivityType type) {
    switch (type) {
      case ActivityType.create:
        return VyseraBadgeVariant.success;
      case ActivityType.update:
        return VyseraBadgeVariant.primary;
      case ActivityType.delete:
        return VyseraBadgeVariant.danger;
      case ActivityType.complete:
        return VyseraBadgeVariant.success;
      case ActivityType.pin:
        return VyseraBadgeVariant.warning;
      case ActivityType.upload:
        return VyseraBadgeVariant.neutral;
      case ActivityType.aiAction:
        return VyseraBadgeVariant.primary;
    }
  }

  Widget _buildActivityTile(BuildContext context, WidgetRef ref, ActivityEntity act, bool isSelected) {
    final notifier = ref.read(activityNotifierProvider.notifier);

    return VyseraCard(
      isBento: false,
      onTap: () => notifier.selectActivity(act),
      child: Row(
        children: [
          Container(
            width: 4.0,
            height: 48.0,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(2.0),
            ),
          ),
          const SizedBox(width: 12.0),
          Icon(_getTargetIcon(act.targetType), size: 20.0, color: Theme.of(context).colorScheme.primary),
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
                        act.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
                      ),
                    ),
                    VyseraBadge(
                      label: act.type.name.toUpperCase(),
                      variant: _getActivityTypeBadgeVariant(act.type),
                    ),
                  ],
                ),
                const SizedBox(height: 2.0),
                Text(
                  act.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activityNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final notifier = ref.read(activityNotifierProvider.notifier);
    final isDesktop = Breakpoints.isDesktop(context);

    // Active Space Cascade Listener
    ref.listen(activeSpaceProvider, (prev, next) {
      notifier.loadTimeline();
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
          onRetry: () => notifier.loadTimeline(),
        ),
      );
    }

    final grouped = state.groupedActivities;
    final selectedAct = state.selectedActivity;

    // Filter Chips Row
    Widget filterBar = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          VyseraChip(
            label: 'All (${state.activities.length})',
            isSelected: state.filter == 'all',
            onTap: () => notifier.setFilter('all'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: 'Today',
            isSelected: state.filter == 'today',
            onTap: () => notifier.setFilter('today'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: 'This Week',
            isSelected: state.filter == 'thisWeek',
            onTap: () => notifier.setFilter('thisWeek'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: 'This Month',
            isSelected: state.filter == 'thisMonth',
            onTap: () => notifier.setFilter('thisMonth'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: '✅ Completed Tasks',
            isSelected: state.filter == 'complete',
            onTap: () => notifier.setFilter('complete'),
          ),
          const SizedBox(width: 6.0),
          VyseraChip(
            label: '🤖 AI Actions',
            isSelected: state.filter == 'aiAction',
            onTap: () => notifier.setFilter('aiAction'),
          ),
        ],
      ),
    );

    // Timeline Stream Widget
    Widget timelineStream = Column(
      children: grouped.entries.map((entry) {
        final groupTitle = entry.key;
        final list = entry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: VyseraSectionCard(
            title: groupTitle,
            subtitle: '${list.length} workspace activity logs',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8.0),
              itemBuilder: (context, index) {
                final act = list[index];
                final isSelected = selectedAct?.id == act.id;
                return _buildActivityTile(context, ref, act, isSelected);
              },
            ),
          ),
        );
      }).toList(),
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
                    Text('📜 Activity Timeline & Audit Feed', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 4.0),
                    Text(
                      activeSpace != null
                          ? 'Audit Feed in Space: ${activeSpace.icon} ${activeSpace.name}'
                          : 'Global Workspace Activity Feed',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                VyseraButton(
                  label: 'Clear History',
                  icon: Icons.delete_outline,
                  variant: VyseraButtonVariant.danger,
                  onPressed: () async {
                    await notifier.clearHistory();
                    if (context.mounted) {
                      VyseraToastService.show(context, message: 'Activity history cleared', type: VyseraToastType.info);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // Filter Bar
            filterBar,
            const SizedBox(height: 20.0),

            // Main Content: Empty State vs Master-Detail / Single Stream
            if (grouped.isEmpty)
              VyseraEmptyState(
                icon: Icons.history_toggle_off,
                title: 'No Activity Found',
                description: 'No activity logs recorded for filter in "${activeSpace?.name ?? 'All Spaces'}".',
              )
            else if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Side: Grouped Timeline Stream
                  Expanded(
                    flex: 6,
                    child: timelineStream,
                  ),
                  const SizedBox(width: 20.0),

                  // Right Side: Detailed Activity Panel
                  Expanded(
                    flex: 4,
                    child: selectedAct == null
                        ? const VyseraEmptyState(
                            icon: Icons.info_outline,
                            title: 'Select Activity Item',
                            description: 'Click on any activity item on the left to inspect detail telemetry.',
                          )
                        : VyseraSectionCard(
                            title: selectedAct.title,
                            subtitle: 'Type: ${selectedAct.type.name.toUpperCase()} • Target: ${selectedAct.targetType.name.toUpperCase()}',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    VyseraBadge(
                                      label: selectedAct.type.name.toUpperCase(),
                                      variant: _getActivityTypeBadgeVariant(selectedAct.type),
                                    ),
                                    const SizedBox(width: 8.0),
                                    VyseraBadge(
                                      label: selectedAct.targetType.name.toUpperCase(),
                                      variant: VyseraBadgeVariant.neutral,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16.0),
                                Text(
                                  selectedAct.description,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 16.0),
                                const VyseraDivider(),
                                const SizedBox(height: 12.0),
                                Text(
                                  'Timestamp: ${selectedAct.timestamp.toIso8601String().replaceAll('T', ' ').substring(0, 19)}',
                                  style: const TextStyle(fontSize: 12.0, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              )
            else
              timelineStream,
          ],
        ),
      ),
    );
  }
}
