import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/state/providers/app_providers.dart';
import '../models/unified_timeline_item.dart';
import '../providers/calendar_providers.dart';
import '../widgets/calendar_event_dialog.dart';
import '../widgets/timeline_item_card.dart';

/// Today view — items that fall on the current target date, grouped by
/// source type with a compact day overview.
class TodayView extends ConsumerWidget {
  const TodayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final day = state.effectiveTargetDate;
    final items = state.timelineForDay(day);

    final events = items.where((i) => i.sourceType == UnifiedTimelineSourceType.calendarEvent).toList();
    final tasks = items.where((i) => i.sourceType == UnifiedTimelineSourceType.taskDue).toList();
    final activities = items.where((i) => i.sourceType == UnifiedTimelineSourceType.activity).toList();
    final notifications = items.where((i) => i.sourceType == UnifiedTimelineSourceType.notification).toList();

    if (items.isEmpty) {
      return VyseraEmptyState(
        icon: Icons.wb_sunny_outlined,
        title: 'Nothing Scheduled Today',
        description: 'No events, task due dates, or activity logs for ${_formatDay(day)} in "${activeSpace?.name ?? 'All Spaces'}".',
        ctaLabel: 'Schedule Event',
        onCtaPressed: () => showCalendarEventDialog(context, ref, initialDate: day),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Day header
        VyseraSectionCard(
          title: '⚡ ${_formatDay(day)}',
          subtitle: '${items.length} item${items.length == 1 ? '' : 's'} on this day',
          child: const SizedBox.shrink(),
        ),
        const SizedBox(height: 16.0),

        // Events section
        if (events.isNotEmpty) ...[
          _sectionHeader(context, '📅 Events', events.length),
          const SizedBox(height: 8.0),
          ...events.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: TimelineItemCard(item: e),
              )),
          const SizedBox(height: 12.0),
        ],

        // Task Due section
        if (tasks.isNotEmpty) ...[
          _sectionHeader(context, '✅ Tasks Due', tasks.length),
          const SizedBox(height: 8.0),
          ...tasks.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: TimelineItemCard(item: t),
              )),
          const SizedBox(height: 12.0),
        ],

        // Activity section
        if (activities.isNotEmpty) ...[
          _sectionHeader(context, '⚡ Activities', activities.length),
          const SizedBox(height: 8.0),
          ...activities.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: TimelineItemCard(item: a),
              )),
          const SizedBox(height: 12.0),
        ],

        // Notifications section
        if (notifications.isNotEmpty) ...[
          _sectionHeader(context, '🔔 Reminders', notifications.length),
          const SizedBox(height: 8.0),
          ...notifications.map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: TimelineItemCard(item: n),
              )),
        ],
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String label, int count) {
    return Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(width: 8.0),
        VyseraBadge(label: '$count', variant: VyseraBadgeVariant.neutral),
      ],
    );
  }

  String _formatDay(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
