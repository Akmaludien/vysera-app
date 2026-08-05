import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../models/unified_timeline_item.dart';
import '../providers/calendar_providers.dart';
import '../widgets/calendar_event_dialog.dart';
import '../widgets/timeline_item_card.dart';

/// Month view — a classic calendar grid (weeks as rows, days as cells).
/// Each day cell shows compact event indicators; tapping a cell opens a
/// bottom sheet with that day's unified timeline items.
class MonthView extends ConsumerWidget {
  const MonthView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarNotifierProvider);
    final target = state.effectiveTargetDate;

    final firstOfMonth = DateTime(target.year, target.month, 1);
    // Leading blank cells for Sunday-start (Web MVP uses Sunday start).
    final leadingBlanks = firstOfMonth.weekday % 7;
    final daysInMonth = DateTime(target.year, target.month + 1, 0).day;
    final totalCells = ((leadingBlanks + daysInMonth) / 7).ceil() * 7;

    final items = state.filteredTimelineItems;
    final now = DateTime.now();
    final isMobile = Breakpoints.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formatMonth(target),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12.0),
        // Weekday header row
        Row(
          children: const [
            'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
          ].map((d) => Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0, color: Colors.grey),
                  ),
                ),
              )).toList(),
        ),
        const SizedBox(height: 8.0),
        // Grid of day cells
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6.0,
            crossAxisSpacing: 6.0,
            childAspectRatio: isMobile ? 0.72 : 1.05,
          ),
          itemCount: totalCells,
          itemBuilder: (context, index) {
            final dayNumber = index - leadingBlanks + 1;
            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox.shrink();
            }
            final day = DateTime(target.year, target.month, dayNumber);
            final dayItems = items.where((i) => _sameDay(i.timestamp, day)).toList();
            final isToday = _sameDay(day, now);
            final isTarget = _sameDay(day, target);

            return _DayCell(
              day: day,
              items: dayItems,
              isToday: isToday,
              isTarget: isTarget,
              isMobile: isMobile,
              onTap: () => _openDaySheet(context, ref, day, dayItems),
              onAdd: () => showCalendarEventDialog(context, ref, initialDate: day),
            );
          },
        ),
      ],
    );
  }

  void _openDaySheet(BuildContext context, WidgetRef ref, DateTime day, List<UnifiedTimelineItem> dayItems) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DaySheet(day: day, items: dayItems),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatMonth(DateTime d) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[d.month - 1]} ${d.year}';
  }
}

class _DayCell extends StatelessWidget {
  final DateTime day;
  final List<UnifiedTimelineItem> items;
  final bool isToday;
  final bool isTarget;
  final bool isMobile;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _DayCell({
    required this.day,
    required this.items,
    required this.isToday,
    required this.isTarget,
    required this.isMobile,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = isTarget
        ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45)
        : isToday
            ? theme.colorScheme.primary.withValues(alpha: 0.12)
            : theme.colorScheme.surface;

    final borderColor = isToday
        ? theme.colorScheme.primary
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.4);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.0),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: borderColor, width: isToday ? 1.4 : 1.0),
        ),
        padding: const EdgeInsets.all(6.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${day.day}',
                  style: TextStyle(
                    fontWeight: isToday || isTarget ? FontWeight.bold : FontWeight.w500,
                    color: isToday ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                  ),
                ),
                InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(4.0),
                  child: Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: Icon(Icons.add_circle_outline, size: 14.0, color: theme.colorScheme.outline),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            // Event indicators (compact dots / chips)
            if (items.isNotEmpty)
              Expanded(
                child: isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final item in items.take(2))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2.0),
                              child: _Dot(item: item),
                            ),
                          if (items.length > 2)
                            Text(
                              '+${items.length - 2}',
                              style: TextStyle(fontSize: 9.0, color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final item in items.take(3))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2.0),
                              child: _MiniChip(item: item),
                            ),
                          if (items.length > 3)
                            Text(
                              '+${items.length - 3}',
                              style: TextStyle(fontSize: 9.0, color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
              )
            else
              const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final UnifiedTimelineItem item;
  const _Dot({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6.0,
          height: 6.0,
          decoration: BoxDecoration(color: Color(item.colorValue), shape: BoxShape.circle),
        ),
        const SizedBox(width: 3.0),
        Expanded(
          child: Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 8.5),
          ),
        ),
      ],
    );
  }
}

class _MiniChip extends StatelessWidget {
  final UnifiedTimelineItem item;
  const _MiniChip({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 1.5),
      decoration: BoxDecoration(
        color: Color(item.colorValue).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4.0),
      ),
      child: Text(
        '${item.icon} ${item.title}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 9.0, fontWeight: FontWeight.w600, color: Color(item.colorValue)),
      ),
    );
  }
}

class _DaySheet extends StatelessWidget {
  final DateTime day;
  final List<UnifiedTimelineItem> items;
  const _DaySheet({required this.day, required this.items});

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final theme = Theme.of(context);

    return Padding(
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
                Text(
                  '${weekdays[day.weekday - 1]}, ${day.day} ${months[day.month - 1]} ${day.year}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
                ),
                const SizedBox(height: 12.0),
                if (items.isEmpty)
                  Text(
                    'Nothing scheduled for this day.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10.0),
                      itemBuilder: (context, index) => TimelineItemCard(item: items[index]),
                    ),
                  ),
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
    );
  }
}
