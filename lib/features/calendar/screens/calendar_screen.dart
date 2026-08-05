import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/calendar_providers.dart';
import '../models/unified_timeline_item.dart';
import '../views/agenda_view.dart';
import '../views/today_view.dart';
import '../views/day_view.dart';
import '../views/week_view.dart';
import '../views/month_view.dart';
import '../widgets/calendar_event_dialog.dart';

/// Calendar Screen — full Calendar Module UI.
///
/// Includes Unified Timeline (Calendar Events + Task Due Dates + Activity +
/// Notifications), Agenda/Today/Day/Week/Month views, date navigation,
/// create/edit/delete dialogs, toast feedback, delete confirmation, empty
/// states, skeleton loading, and responsive Desktop/Tablet/Mobile layouts.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final notifier = ref.read(calendarNotifierProvider.notifier);
    final isMobile = Breakpoints.isMobile(context);

    // Active Space Cascade Listener
    ref.listen(activeSpaceProvider, (prev, next) {
      notifier.loadEvents();
    });

    if (state.isLoading && state.events.isEmpty) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 300.0),
      );
    }

    if (state.error != null && state.events.isEmpty) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => notifier.loadEvents(),
        ),
      );
    }

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, ref, activeSpace?.name, activeSpace?.icon),
            const SizedBox(height: 16.0),
            _buildControls(context, ref, state),
            const SizedBox(height: 16.0),
            _buildDateNavigator(context, ref, state),
            const SizedBox(height: 16.0),

            // --- ACTIVE VIEW ---
            if (state.viewMode == CalendarViewMode.agenda)
              const AgendaView()
            else if (state.viewMode == CalendarViewMode.today)
              const TodayView()
            else if (state.viewMode == CalendarViewMode.day)
              const DayView()
            else if (state.viewMode == CalendarViewMode.week)
              const WeekView()
            else
              const MonthView(),
            const SizedBox(height: 24.0),

            // --- SUMMARY STRIP (desktop only) ---
            if (!isMobile) _buildSummaryStrip(context, ref, state),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref,
    String? spaceName,
    String? spaceIcon,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📅 Calendar & Unified Timeline', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 4.0),
            Text(
              spaceName != null ? 'Filtered by Space: $spaceIcon $spaceName' : 'All Workspace Events & Timeline',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        VyseraButton(
          label: 'New Event',
          icon: Icons.add,
          onPressed: () => showCalendarEventDialog(context, ref),
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, WidgetRef ref, CalendarState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search + type filter + sort (responsive: stack on narrow screens)
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 640;

            final searchField = VyseraSearchField(
              placeholder: 'Search events, tasks, activities, reminders...',
              onChanged: (val) => ref.read(calendarNotifierProvider.notifier).setSearchQuery(val),
            );
            final typeDropdown = VyseraDropdown<String>(
              label: 'Type',
              value: state.selectedEventType,
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All')),
                DropdownMenuItem(value: 'events', child: Text('Events')),
                DropdownMenuItem(value: 'tasks', child: Text('Tasks')),
                DropdownMenuItem(value: 'activities', child: Text('Activities')),
                DropdownMenuItem(value: 'notifications', child: Text('Reminders')),
              ],
              onChanged: (val) {
                if (val != null) ref.read(calendarNotifierProvider.notifier).setEventType(val);
              },
            );
            final sortDropdown = VyseraDropdown<String>(
              label: 'Sort',
              value: ref.read(calendarNotifierProvider.notifier).sortByLabel,
              items: const [
                DropdownMenuItem(value: 'date_asc', child: Text('Date ↑')),
                DropdownMenuItem(value: 'date_desc', child: Text('Date ↓')),
              ],
              onChanged: (val) {
                if (val != null) ref.read(calendarNotifierProvider.notifier).setSortBy(val);
              },
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  searchField,
                  const SizedBox(height: 12.0),
                  typeDropdown,
                  const SizedBox(height: 12.0),
                  sortDropdown,
                ],
              );
            }

            return Row(
              children: [
                Expanded(flex: 5, child: searchField),
                const SizedBox(width: 12.0),
                Expanded(flex: 3, child: typeDropdown),
                const SizedBox(width: 12.0),
                Expanded(flex: 2, child: sortDropdown),
              ],
            );
          },
        ),
        const SizedBox(height: 12.0),

        // View mode chips (Agenda / Today / Day / Week / Month)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _viewChip(context, ref, state, 'agenda', '📅 Agenda'),
              const SizedBox(width: 6.0),
              _viewChip(context, ref, state, 'today', '⚡ Today'),
              const SizedBox(width: 6.0),
              _viewChip(context, ref, state, 'day', '📆 Day'),
              const SizedBox(width: 6.0),
              _viewChip(context, ref, state, 'week', '📊 Week'),
              const SizedBox(width: 6.0),
              _viewChip(context, ref, state, 'month', '🗓️ Month'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _viewChip(BuildContext context, WidgetRef ref, CalendarState state, String mode, String label) {
    return VyseraChip(
      label: label,
      isSelected: state.viewMode.name == mode,
      onTap: () => ref.read(calendarNotifierProvider.notifier).setViewMode(mode),
    );
  }

  Widget _buildDateNavigator(BuildContext context, WidgetRef ref, CalendarState state) {
    final notifier = ref.read(calendarNotifierProvider.notifier);
    final date = state.effectiveTargetDate;
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    final String title;
    switch (state.viewMode) {
      case CalendarViewMode.today:
      case CalendarViewMode.day:
        title = '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
        break;
      case CalendarViewMode.week:
        title = 'Week of ${date.day} ${months[date.month - 1]} ${date.year}';
        break;
      case CalendarViewMode.month:
        title = '${months[date.month - 1]} ${date.year}';
        break;
      case CalendarViewMode.agenda:
        title = 'Unified Timeline';
    }

    final isToday = _isToday(date);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: Row(
        children: [
          VyseraIconButton(
            icon: Icons.chevron_left,
            tooltip: 'Previous',
            onPressed: () => notifier.goToPrevious(),
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.0),
              ),
            ),
          ),
          VyseraIconButton(
            icon: Icons.chevron_right,
            tooltip: 'Next',
            onPressed: () => notifier.goToNext(),
          ),
          const SizedBox(width: 4.0),
          VyseraButton(
            label: 'Today',
            variant: VyseraButtonVariant.outline,
            size: VyseraButtonSize.sm,
            onPressed: isToday ? null : () => notifier.goToToday(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStrip(BuildContext context, WidgetRef ref, CalendarState state) {
    final items = state.filteredTimelineItems;
    final events = items.where((i) => i.sourceType == UnifiedTimelineSourceType.calendarEvent).length;
    final tasks = items.where((i) => i.sourceType == UnifiedTimelineSourceType.taskDue).length;
    final activities = items.where((i) => i.sourceType == UnifiedTimelineSourceType.activity).length;
    final notifications = items.where((i) => i.sourceType == UnifiedTimelineSourceType.notification).length;

    return Row(
      children: [
        _summaryCard(context, '📅 Events', events, VyseraBadgeVariant.primary),
        const SizedBox(width: 12.0),
        _summaryCard(context, '✅ Tasks Due', tasks, VyseraBadgeVariant.danger),
        const SizedBox(width: 12.0),
        _summaryCard(context, '⚡ Activities', activities, VyseraBadgeVariant.success),
        const SizedBox(width: 12.0),
        _summaryCard(context, '🔔 Reminders', notifications, VyseraBadgeVariant.warning),
      ],
    );
  }

  Widget _summaryCard(BuildContext context, String label, int count, VyseraBadgeVariant variant) {
    return Expanded(
      child: VyseraSectionCard(
        title: label,
        subtitle: '$count item${count == 1 ? '' : 's'}',
        trailing: VyseraBadge(label: '$count', variant: variant),
        child: const SizedBox.shrink(),
      ),
    );
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }
}
