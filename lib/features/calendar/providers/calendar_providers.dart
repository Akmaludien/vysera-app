import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/unified_timeline_item.dart';

enum CalendarMode { agenda, day, week, month }
enum CalendarViewMode { agenda, today, day, week, month }
enum CalendarSortBy { timeAsc, timeDesc, titleAsc }

class CalendarState {
  final CalendarMode mode;
  final CalendarViewMode viewMode;
  final DateTime selectedDate;
  final DateTime? targetDate;
  final String? selectedEventType;
  final CalendarSortBy sortBy;
  final String searchQuery;
  final bool isLoading;
  final String? error;
  final List<UnifiedTimelineItem> events;

  const CalendarState({
    this.mode = CalendarMode.month,
    this.viewMode = CalendarViewMode.agenda,
    required this.selectedDate,
    this.targetDate,
    this.selectedEventType,
    this.sortBy = CalendarSortBy.timeAsc,
    this.searchQuery = '',
    this.isLoading = false,
    this.error,
    this.events = const [],
  });

  DateTime get effectiveTargetDate => targetDate ?? selectedDate;

  List<UnifiedTimelineItem> get filteredTimelineItems {
    var items = List<UnifiedTimelineItem>.from(events);
    if (selectedEventType != null && selectedEventType!.isNotEmpty && selectedEventType != 'all') {
      items = items.where((i) => i.itemType == selectedEventType).toList();
    }
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      items = items.where((i) => i.title.toLowerCase().contains(q) || i.subtitle.toLowerCase().contains(q)).toList();
    }
    switch (sortBy) {
      case CalendarSortBy.timeAsc:
        items.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        break;
      case CalendarSortBy.timeDesc:
        items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        break;
      case CalendarSortBy.titleAsc:
        items.sort((a, b) => a.title.compareTo(b.title));
        break;
    }
    return items;
  }

  List<UnifiedTimelineItem> timelineForDay(DateTime day) {
    return events.where((i) =>
      i.timestamp.year == day.year &&
      i.timestamp.month == day.month &&
      i.timestamp.day == day.day
    ).toList();
  }

  CalendarState copyWith({
    CalendarMode? mode,
    CalendarViewMode? viewMode,
    DateTime? selectedDate,
    DateTime? targetDate,
    String? selectedEventType,
    CalendarSortBy? sortBy,
    String? searchQuery,
    bool? isLoading,
    String? error,
    List<UnifiedTimelineItem>? events,
  }) {
    return CalendarState(
      mode: mode ?? this.mode,
      viewMode: viewMode ?? this.viewMode,
      selectedDate: selectedDate ?? this.selectedDate,
      targetDate: targetDate ?? this.targetDate,
      selectedEventType: selectedEventType ?? this.selectedEventType,
      sortBy: sortBy ?? this.sortBy,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      events: events ?? this.events,
    );
  }
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  CalendarNotifier({List<UnifiedTimelineItem>? initialEvents}) : super(CalendarState(selectedDate: DateTime.now(), events: initialEvents ?? []));

  String get sortByLabel => state.sortBy == CalendarSortBy.timeAsc ? 'date_asc' : 'date_desc';

  void loadEvents() {
    state = state.copyWith(isLoading: false, events: []);
  }

  void setViewMode(dynamic mode) {
    if (mode is CalendarViewMode) {
      state = state.copyWith(viewMode: mode);
    } else if (mode is CalendarMode) {
      state = state.copyWith(mode: mode);
    } else if (mode is String) {
      switch (mode.toLowerCase()) {
        case 'agenda':
          state = state.copyWith(viewMode: CalendarViewMode.agenda);
          break;
        case 'today':
          state = state.copyWith(viewMode: CalendarViewMode.today);
          break;
        case 'day':
          state = state.copyWith(viewMode: CalendarViewMode.day);
          break;
        case 'week':
          state = state.copyWith(viewMode: CalendarViewMode.week);
          break;
        case 'month':
        default:
          state = state.copyWith(viewMode: CalendarViewMode.month);
          break;
      }
    }
  }

  void setSelectedDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void setSelectedEventType(String? type) {
    state = state.copyWith(selectedEventType: type);
  }

  void setEventType(String? type) {
    state = state.copyWith(selectedEventType: type);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSortBy(dynamic sort) {
    if (sort is CalendarSortBy) {
      state = state.copyWith(sortBy: sort);
    } else if (sort is String) {
      if (sort == 'date_desc') {
        state = state.copyWith(sortBy: CalendarSortBy.timeDesc);
      } else {
        state = state.copyWith(sortBy: CalendarSortBy.timeAsc);
      }
    }
  }

  void setTargetDate(DateTime date) {
    state = state.copyWith(targetDate: date);
  }

  void previousPeriod() {
    state = state.copyWith(selectedDate: state.selectedDate.subtract(const Duration(days: 1)));
  }

  void goToPrevious() => previousPeriod();

  void nextPeriod() {
    state = state.copyWith(selectedDate: state.selectedDate.add(const Duration(days: 1)));
  }

  void goToNext() => nextPeriod();

  void jumpToToday() {
    state = state.copyWith(selectedDate: DateTime.now());
  }

  void goToToday() => jumpToToday();

  Future<void> createEvent({
    required String title,
    required DateTime date,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    String? location,
    bool? isAllDay,
    UnifiedTimelineSourceType sourceType = UnifiedTimelineSourceType.calendarEvent,
  }) async {
    final newItem = UnifiedTimelineItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sourceType: sourceType,
      title: title,
      timestamp: date,
    );
    state = state.copyWith(events: [...state.events, newItem]);
  }

  Future<void> updateEvent(
    dynamic idOrEvent, {
    String? title,
    DateTime? date,
    UnifiedTimelineSourceType sourceType = UnifiedTimelineSourceType.calendarEvent,
  }) async {
    final targetId = idOrEvent is String ? idOrEvent : (idOrEvent.id as String);
    final targetTitle = title ?? (idOrEvent is String ? 'Updated Event' : idOrEvent.title as String);
    final targetDate = date ?? DateTime.now();

    final updated = state.events.map((e) {
      if (e.id == targetId) {
        return UnifiedTimelineItem(id: targetId, sourceType: sourceType, title: targetTitle, timestamp: targetDate);
      }
      return e;
    }).toList();
    state = state.copyWith(events: updated);
  }

  Future<void> deleteEvent(String id) async {
    state = state.copyWith(events: state.events.where((e) => e.id != id).toList());
  }
}

final calendarNotifierProvider = StateNotifierProvider<CalendarNotifier, CalendarState>((ref) {
  return CalendarNotifier();
});

final calendarStateProvider = StateProvider<CalendarState>((ref) {
  return ref.watch(calendarNotifierProvider);
});

final getCalendarTimelineUseCaseProvider = Provider<dynamic>((ref) {
  return null;
});
