import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/calendar_event_entity.dart';
import '../../../core/domain/usecases/calendar_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';
import '../../activity/providers/activity_providers.dart';
import '../../notifications/providers/notification_providers.dart';
import '../engine/calendar_timeline_builder.dart';
import '../models/unified_timeline_item.dart';

final getCalendarTimelineUseCaseProvider = Provider((ref) => GetCalendarTimelineUseCase(ref.watch(calendarRepoProvider)));
final createCalendarEventUseCaseProvider = Provider((ref) => CreateCalendarEventUseCase(ref.watch(calendarRepoProvider)));
final updateCalendarEventUseCaseProvider = Provider((ref) => UpdateCalendarEventUseCase(ref.watch(calendarRepoProvider)));
final deleteCalendarEventUseCaseProvider = Provider((ref) => DeleteCalendarEventUseCase(ref.watch(calendarRepoProvider)));

/// Reusable [CalendarTimelineBuilder] instance (Calendar Engine).
final calendarTimelineBuilderProvider = Provider((ref) => const CalendarTimelineBuilder());

class CalendarState {
  final List<CalendarEventEntity> events;
  final List<UnifiedTimelineItem> timelineItems;
  final String viewMode; // 'agenda' | 'today' | 'day' | 'week' | 'month'
  final DateTime? targetDate;
  final String searchQuery;
  final String selectedEventType; // 'all' | 'events' | 'tasks' | 'activities' | 'notifications'
  final String sortBy; // 'date_asc' | 'date_desc'
  final bool isLoading;
  final String? error;

  const CalendarState({
    this.events = const [],
    this.timelineItems = const [],
    this.viewMode = 'agenda',
    this.targetDate,
    this.searchQuery = '',
    this.selectedEventType = 'all',
    this.sortBy = 'date_asc',
    this.isLoading = false,
    this.error,
  });

  /// The effective date used for view filtering. Defaults to today.
  DateTime get effectiveTargetDate => targetDate ?? DateTime.now();

  /// Backward-compatible: filters/sorts only the raw [CalendarEventEntity] list.
  List<CalendarEventEntity> get filteredEvents {
    var filtered = events.where((e) {
      final matchesSearch = e.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          e.description.toLowerCase().contains(searchQuery.toLowerCase()) ||
          e.location.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesSearch;
    }).toList();

    if (sortBy == 'date_asc') {
      filtered.sort((a, b) => a.startTime.compareTo(b.startTime));
    } else {
      filtered.sort((a, b) => b.startTime.compareTo(a.startTime));
    }

    return filtered;
  }

  /// Unified Timeline: filters/sorts the merged multi-source timeline items.
  List<UnifiedTimelineItem> get filteredTimelineItems {
    var filtered = timelineItems.where((item) {
      final matchesSearch = searchQuery.isEmpty ||
          item.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          item.subtitle.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesType = _matchesEventType(item.sourceType);
      return matchesSearch && matchesType;
    }).toList();

    if (sortBy == 'date_desc') {
      filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } else {
      filtered.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }

    return filtered;
  }

  /// Items (any source) that fall on the given calendar day.
  List<UnifiedTimelineItem> timelineForDay(DateTime day) {
    return const CalendarTimelineBuilder().itemsForDay(filteredTimelineItems, day);
  }

  bool _matchesEventType(UnifiedTimelineSourceType type) {
    switch (selectedEventType) {
      case 'events':
        return type == UnifiedTimelineSourceType.calendarEvent;
      case 'tasks':
        return type == UnifiedTimelineSourceType.taskDue;
      case 'activities':
        return type == UnifiedTimelineSourceType.activity;
      case 'notifications':
        return type == UnifiedTimelineSourceType.notification;
      default:
        return true;
    }
  }

  CalendarState copyWith({
    List<CalendarEventEntity>? events,
    List<UnifiedTimelineItem>? timelineItems,
    String? viewMode,
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? searchQuery,
    String? selectedEventType,
    String? sortBy,
    bool? isLoading,
    String? error,
  }) {
    return CalendarState(
      events: events ?? this.events,
      timelineItems: timelineItems ?? this.timelineItems,
      viewMode: viewMode ?? this.viewMode,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      searchQuery: searchQuery ?? this.searchQuery,
      selectedEventType: selectedEventType ?? this.selectedEventType,
      sortBy: sortBy ?? this.sortBy,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  final Ref ref;

  CalendarNotifier(this.ref) : super(const CalendarState()) {
    loadEvents();
  }

  Future<void> loadEvents() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);
    final useCase = ref.read(getCalendarTimelineUseCaseProvider);

    final res = await useCase.execute(spaceId: activeSpace?.id);

    if (res.isSuccess) {
      state = state.copyWith(
        events: res.valueOrNull ?? [],
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }

    // Always refresh the Unified Timeline (Calendar + Tasks + Activity + Notifs).
    await loadUnifiedTimeline();
  }

  /// Fetches all four sources and merges them into the Unified Timeline.
  /// Pure aggregation — never duplicates data, only references raw entities.
  Future<void> loadUnifiedTimeline() async {
    final activeSpace = ref.read(activeSpaceProvider);
    final spaceId = activeSpace?.id;

    final tasksRes = await ref.read(getTasksUseCaseProvider).execute(spaceId: spaceId);
    final actsRes = await ref.read(getTimelineUseCaseProvider).execute(spaceId: spaceId);
    final notifsRes = await ref.read(getPendingNotificationsUseCaseProvider).execute(spaceId: spaceId);

    final builder = ref.read(calendarTimelineBuilderProvider);
    final timeline = builder.buildUnifiedTimeline(
      events: state.events,
      tasks: tasksRes.valueOrNull ?? [],
      activities: actsRes.valueOrNull ?? [],
      notifications: notifsRes.valueOrNull ?? [],
      spaceId: spaceId,
      viewMode: state.viewMode,
      targetDate: state.effectiveTargetDate,
    );

    state = state.copyWith(timelineItems: timeline);
  }

  void setViewMode(String mode) {
    if (!CalendarViewMode.isValid(mode)) return;
    state = state.copyWith(viewMode: mode);
    loadUnifiedTimeline();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setEventType(String type) {
    state = state.copyWith(selectedEventType: type);
  }

  void setSortBy(String sort) {
    state = state.copyWith(sortBy: sort);
  }

  void setTargetDate(DateTime date) {
    state = state.copyWith(targetDate: date);
    loadUnifiedTimeline();
  }

  /// Navigate to the previous day/week/month depending on current view mode.
  void goToPrevious() {
    final current = state.effectiveTargetDate;
    switch (state.viewMode) {
      case CalendarViewMode.day:
      case CalendarViewMode.today:
        setTargetDate(current.subtract(const Duration(days: 1)));
        break;
      case CalendarViewMode.week:
        setTargetDate(current.subtract(const Duration(days: 7)));
        break;
      case CalendarViewMode.month:
        setTargetDate(DateTime(current.year, current.month - 1, 1));
        break;
      default:
        setTargetDate(current.subtract(const Duration(days: 7)));
    }
  }

  /// Navigate to the next day/week/month depending on current view mode.
  void goToNext() {
    final current = state.effectiveTargetDate;
    switch (state.viewMode) {
      case CalendarViewMode.day:
      case CalendarViewMode.today:
        setTargetDate(current.add(const Duration(days: 1)));
        break;
      case CalendarViewMode.week:
        setTargetDate(current.add(const Duration(days: 7)));
        break;
      case CalendarViewMode.month:
        setTargetDate(DateTime(current.year, current.month + 1, 1));
        break;
      default:
        setTargetDate(current.add(const Duration(days: 7)));
    }
  }

  /// Jump back to today's date.
  void goToToday() {
    setTargetDate(DateTime.now());
  }

  Future<bool> createEvent({
    CalendarEventEntity? event,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    String? location,
    bool? isAllDay,
  }) async {
    final activeSpace = ref.read(activeSpaceProvider);
    final entity = event ??
        CalendarEventEntity(
          id: 'event_${DateTime.now().millisecondsSinceEpoch}',
          title: title ?? 'Untitled Event',
          description: description ?? '',
          spaceId: activeSpace?.id,
          startTime: startTime ?? DateTime.now(),
          endTime: endTime ?? DateTime.now().add(const Duration(hours: 1)),
          location: location ?? 'Google Meet',
          isAllDay: isAllDay ?? false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

    final useCase = ref.read(createCalendarEventUseCaseProvider);
    final res = await useCase.execute(entity);
    if (res.isSuccess) {
      await loadEvents();
      return true;
    }
    return false;
  }

  Future<bool> updateEvent(CalendarEventEntity event) async {
    final useCase = ref.read(updateCalendarEventUseCaseProvider);
    final res = await useCase.execute(event);
    if (res.isSuccess) {
      await loadEvents();
      return true;
    }
    return false;
  }

  Future<bool> deleteEvent(String id) async {
    final useCase = ref.read(deleteCalendarEventUseCaseProvider);
    final res = await useCase.execute(id);
    if (res.isSuccess) {
      await loadEvents();
      return true;
    }
    return false;
  }

  Future<void> refresh() async {
    await loadEvents();
  }
}

final calendarNotifierProvider = StateNotifierProvider<CalendarNotifier, CalendarState>((ref) {
  return CalendarNotifier(ref);
});
