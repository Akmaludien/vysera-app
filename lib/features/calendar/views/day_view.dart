import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../models/unified_timeline_item.dart';
import '../providers/calendar_providers.dart';
import '../widgets/calendar_event_dialog.dart';
import '../widgets/timeline_item_card.dart';

/// Day view — a 24-hour time grid with event chips placed on their hour slot.
class DayView extends ConsumerWidget {
  const DayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarNotifierProvider);
    final day = state.effectiveTargetDate;
    final items = state.timelineForDay(day);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _formatDay(day),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            VyseraBadge(
              label: '${items.length} item${items.length == 1 ? '' : 's'}',
              variant: items.isEmpty ? VyseraBadgeVariant.neutral : VyseraBadgeVariant.primary,
            ),
          ],
        ),
        const SizedBox(height: 16.0),
        if (items.isEmpty)
          VyseraEmptyState(
            icon: Icons.event_busy_outlined,
            title: 'No Events This Day',
            description: 'Nothing scheduled for ${_formatDay(day)}.',
            ctaLabel: 'Schedule Event',
            onCtaPressed: () => showCalendarEventDialog(context, ref, initialDate: day),
          )
        else
          _buildTimeGrid(context, ref, items, day),
      ],
    );
  }

  Widget _buildTimeGrid(BuildContext context, WidgetRef ref, List<UnifiedTimelineItem> items, DateTime day) {
    // Build a map of hour -> items for compact rendering.
    final Map<int, List<UnifiedTimelineItem>> byHour = {};
    for (final item in items) {
      final hour = item.timestamp.hour;
      byHour.putIfAbsent(hour, () => []).add(item);
    }

    final theme = Theme.of(context);
    final now = DateTime.now();
    final isToday = day.year == now.year && day.month == now.month && day.day == now.day;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 24 * 64.0, // 24 hours * 64px per hour
        child: ListView.builder(
          itemCount: 24,
          itemBuilder: (context, hour) {
            final hourItems = byHour[hour] ?? const [];
            final isCurrentHour = isToday && hour == now.hour;

            return Container(
              height: 64.0,
              decoration: BoxDecoration(
                color: isCurrentHour ? theme.colorScheme.primaryContainer.withValues(alpha: 0.25) : null,
                border: Border(
                  bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.4)),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 52.0,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4.0, left: 8.0),
                      child: Text(
                        _formatHour(hour),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isCurrentHour ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isCurrentHour ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: hourItems.isEmpty
                          ? null
                          : Wrap(
                              spacing: 6.0,
                              runSpacing: 6.0,
                              children: hourItems.map((item) {
                                return InkWell(
                                  onTap: () => _openItem(context, ref, item),
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                                    decoration: BoxDecoration(
                                      color: Color(item.colorValue).withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8.0),
                                      border: Border.all(color: Color(item.colorValue).withValues(alpha: 0.4)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(item.icon, style: const TextStyle(fontSize: 12.0)),
                                        const SizedBox(width: 4.0),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(maxWidth: 180.0),
                                          child: Text(
                                            item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.w600,
                                              color: Color(item.colorValue),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openItem(BuildContext context, WidgetRef ref, UnifiedTimelineItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ItemSheet(item: item),
    );
  }

  String _formatDay(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$h12 $period';
  }
}

class _ItemSheet extends StatelessWidget {
  final UnifiedTimelineItem item;
  const _ItemSheet({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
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
                const SizedBox(height: 8.0),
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
    );
  }
}
