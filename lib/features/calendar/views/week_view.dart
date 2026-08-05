import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../engine/calendar_timeline_builder.dart';
import '../models/unified_timeline_item.dart';
import '../providers/calendar_providers.dart';
import '../widgets/calendar_event_dialog.dart';
import '../widgets/timeline_item_card.dart';

/// Week view — a 7-column (Sun–Sat) day grid. Each day column shows a compact
/// list of the unified timeline items that fall on that date.
class WeekView extends ConsumerWidget {
  const WeekView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarNotifierProvider);
    final builder = const CalendarTimelineBuilder();
    final weekStart = builder.startOfWeek(state.effectiveTargetDate);

    final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    final now = DateTime.now();

    final isMobile = Breakpoints.isMobile(context);
    final isDesktop = Breakpoints.isDesktop(context);

    if (isMobile) {
      // Mobile: vertical list of days, each day is a section card.
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12.0),
        itemBuilder: (context, index) {
          final day = days[index];
          final dayItems = builder.itemsForDay(state.filteredTimelineItems, day);
          final isToday = _sameDay(day, now);
          return _DayColumnCard(
            day: day,
            items: dayItems,
            isToday: isToday,
            onAdd: () => showCalendarEventDialog(context, ref, initialDate: day),
          );
        },
      );
    }

    // Desktop / tablet: horizontal row of day columns.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < days.length; i++) ...[
          if (i > 0) const SizedBox(width: 10.0),
          Expanded(
            child: _DayColumnCard(
              day: days[i],
              items: builder.itemsForDay(state.filteredTimelineItems, days[i]),
              isToday: _sameDay(days[i], now),
              isDesktop: isDesktop,
              onAdd: () => showCalendarEventDialog(context, ref, initialDate: days[i]),
            ),
          ),
        ],
      ],
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayColumnCard extends StatelessWidget {
  final DateTime day;
  final List<UnifiedTimelineItem> items;
  final bool isToday;
  final bool isDesktop;
  final VoidCallback onAdd;

  const _DayColumnCard({
    required this.day,
    required this.items,
    required this.isToday,
    this.isDesktop = true,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    final bg = isToday ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35) : theme.colorScheme.surface;
    final borderColor = isToday ? theme.colorScheme.primary : theme.colorScheme.outlineVariant.withValues(alpha: 0.5);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: borderColor, width: isToday ? 1.6 : 1.0),
      ),
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weekdays[day.weekday - 1],
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: isToday ? FontWeight.bold : FontWeight.w600,
                      color: isToday ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${day.day} ${months[day.month - 1]}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
              if (items.isNotEmpty)
                VyseraBadge(
                  label: '${items.length}',
                  variant: isToday ? VyseraBadgeVariant.primary : VyseraBadgeVariant.neutral,
                ),
            ],
          ),
          const SizedBox(height: 8.0),
          if (items.isEmpty)
            InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(8.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4), style: BorderStyle.solid),
                ),
                child: Icon(Icons.add, size: 18.0, color: theme.colorScheme.outline),
              ),
            )
          else
            Column(
              children: [
                for (final item in items.take(isDesktop ? 3 : 4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: _CompactItemChip(item: item),
                  ),
                if (items.length > (isDesktop ? 3 : 4))
                  Text(
                    '+${items.length - (isDesktop ? 3 : 4)} more',
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CompactItemChip extends StatelessWidget {
  final UnifiedTimelineItem item;
  const _CompactItemChip({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => Padding(
            padding: const EdgeInsets.all(8.0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0)),
                      const SizedBox(height: 10.0),
                      TimelineItemCard(item: item),
                      const SizedBox(height: 8.0),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(8.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
        decoration: BoxDecoration(
          color: Color(item.colorValue).withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: Color(item.colorValue).withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Text(item.icon, style: const TextStyle(fontSize: 11.0)),
            const SizedBox(width: 4.0),
            Expanded(
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w600, color: Color(item.colorValue)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
