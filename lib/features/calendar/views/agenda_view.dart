import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/calendar_providers.dart';
import '../widgets/calendar_event_dialog.dart';
import '../widgets/timeline_item_card.dart';

/// Agenda view — full unified chronological feed (all sources merged).
class AgendaView extends ConsumerWidget {
  const AgendaView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final items = state.filteredTimelineItems;

    if (items.isEmpty) {
      return VyseraEmptyState(
        icon: Icons.calendar_month_outlined,
        title: 'No Timeline Events Found',
        description: 'No events, task due dates, or activity logs found for view mode "AGENDA" in "${activeSpace?.name ?? 'All Spaces'}".',
        ctaLabel: 'Schedule Event',
        onCtaPressed: () => showCalendarEventDialog(context, ref),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12.0),
      itemBuilder: (context, index) => TimelineItemCard(item: items[index]),
    );
  }
}
