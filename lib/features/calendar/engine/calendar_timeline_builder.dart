import '../../../core/domain/entities/activity_entity.dart';
import '../../../core/domain/entities/calendar_event_entity.dart';
import '../../../core/domain/entities/notification_entity.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../models/unified_timeline_item.dart';

/// View modes supported by the Calendar Module (matches Web MVP contract).
class CalendarViewMode {
  static const String agenda = 'agenda';
  static const String today = 'today';
  static const String day = 'day';
  static const String week = 'week';
  static const String month = 'month';

  static const List<String> all = [agenda, today, day, week, month];

  static bool isValid(String mode) => all.contains(mode);
}

/// Calendar Engine — Dart port of the Web MVP `CalendarService`.
///
/// Pure framework-agnostic orchestration engine that combines Calendar Events,
/// Task Due Dates, Activity Timeline, and Notifications into a single unified
/// timeline representation. It never duplicates data: the returned
/// [UnifiedTimelineItem]s only *reference* the original entities via
/// [UnifiedTimelineItem.rawEntity].
class CalendarTimelineBuilder {
  const CalendarTimelineBuilder();

  /// Aggregates and merges multi-source domain items into a unified timeline.
  ///
  /// [viewMode] must be one of [CalendarViewMode.all] values.
  /// [targetDate] drives the date-range filtering for today/day/week/month.
  List<UnifiedTimelineItem> buildUnifiedTimeline({
    List<CalendarEventEntity> events = const [],
    List<TaskEntity> tasks = const [],
    List<ActivityEntity> activities = const [],
    List<NotificationEntity> notifications = const [],
    String? spaceId,
    String viewMode = CalendarViewMode.agenda,
    DateTime? targetDate,
  }) {
    final unified = <UnifiedTimelineItem>[];

    // Filter by Active Space Context if specified (no mutation, new lists).
    final filteredEvents = spaceId != null ? events.where((e) => e.spaceId == spaceId).toList() : events;
    final filteredTasks = spaceId != null ? tasks.where((t) => t.spaceId == spaceId).toList() : tasks;
    final filteredActivities = spaceId != null ? activities.where((a) => a.spaceId == spaceId).toList() : activities;
    final filteredNotifs = spaceId != null ? notifications.where((n) => n.spaceId == spaceId).toList() : notifications;

    // 1. Map Calendar Events
    for (final e in filteredEvents) {
      unified.add(
        UnifiedTimelineItem(
          id: 'timeline_event_${e.id}',
          sourceType: UnifiedTimelineSourceType.calendarEvent,
          title: e.title,
          subtitle: e.location.isNotEmpty ? '📍 ${e.location} • ${e.description}' : e.description,
          timestamp: e.startTime,
          spaceId: e.spaceId,
          targetRoute: '/calendar',
          colorValue: 0xFF4F46E5, // Indigo (matches Web MVP)
          icon: '📅',
          rawEntity: e,
        ),
      );
    }

    // 2. Map Task Due Dates (only tasks with a dueDate)
    const priorityColorMap = {
      'urgent': 0xFFE11D48,
      'high': 0xFFF59E0B,
      'medium': 0xFF4F46E5,
      'low': 0xFF64748B,
    };
    for (final t in filteredTasks) {
      final dueDate = t.dueDate;
      if (dueDate == null || dueDate.isEmpty) continue;
      // Due Date at 09:00 AM local (matches Web MVP 09:00 behavior)
      final dueTimestamp = _parseDueDate(dueDate);
      unified.add(
        UnifiedTimelineItem(
          id: 'timeline_task_${t.id}',
          sourceType: UnifiedTimelineSourceType.taskDue,
          title: 'Task Due: ${t.title}',
          subtitle: 'Status: ${t.status.name.toUpperCase()} • Priority: ${t.priority.name.toUpperCase()}',
          timestamp: dueTimestamp,
          spaceId: t.spaceId,
          targetRoute: '/tasks',
          colorValue: priorityColorMap[t.priority.name] ?? 0xFF4F46E5,
          icon: '✅',
          rawEntity: t,
        ),
      );
    }

    // 3. Map Activity Timeline Events
    for (final a in filteredActivities) {
      unified.add(
        UnifiedTimelineItem(
          id: 'timeline_act_${a.id}',
          sourceType: UnifiedTimelineSourceType.activity,
          title: a.title,
          subtitle: '${a.type.name.toUpperCase()} • ${a.description}',
          timestamp: a.timestamp,
          spaceId: a.spaceId,
          targetRoute: '/activity',
          colorValue: 0xFF10B981, // Emerald green (matches Web MVP)
          icon: '⚡',
          rawEntity: a,
        ),
      );
    }

    // 4. Map Scheduled Notifications & Reminders
    for (final n in filteredNotifs) {
      unified.add(
        UnifiedTimelineItem(
          id: 'timeline_notif_${n.id}',
          sourceType: UnifiedTimelineSourceType.notification,
          title: n.title,
          subtitle: 'Alert • ${n.message}',
          timestamp: n.createdAt,
          spaceId: n.spaceId,
          targetRoute: '/notifications',
          colorValue: 0xFF8B5CF6, // Purple (matches Web MVP)
          icon: '🔔',
          rawEntity: n,
        ),
      );
    }

    // Sort chronologically (oldest → newest)
    unified.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Filter by Date Range based on viewMode
    return filterByViewMode(unified, viewMode, targetDate ?? DateTime.now());
  }

  /// Filters timeline items based on view-mode date range (Web MVP parity).
  List<UnifiedTimelineItem> filterByViewMode(
    List<UnifiedTimelineItem> items,
    String viewMode,
    DateTime targetDate,
  ) {
    if (viewMode == CalendarViewMode.today || viewMode == CalendarViewMode.day) {
      final dayStart = DateTime(targetDate.year, targetDate.month, targetDate.day);
      final dayEnd = dayStart.add(const Duration(days: 1));
      return items
          .where((item) => !item.timestamp.isBefore(dayStart) && item.timestamp.isBefore(dayEnd))
          .toList();
    }

    if (viewMode == CalendarViewMode.week) {
      final weekStart = startOfWeek(targetDate);
      final endOfWeek = weekStart.add(const Duration(days: 7));
      return items
          .where((item) => !item.timestamp.isBefore(weekStart) && item.timestamp.isBefore(endOfWeek))
          .toList();
    }

    if (viewMode == CalendarViewMode.month) {
      final monthStart = DateTime(targetDate.year, targetDate.month, 1);
      final monthEnd = DateTime(targetDate.year, targetDate.month + 1, 1);
      return items
          .where((item) => !item.timestamp.isBefore(monthStart) && item.timestamp.isBefore(monthEnd))
          .toList();
    }

    // Default 'agenda' returns all upcoming/recent items (Web MVP parity).
    return items;
  }

  /// Items that fall on the given calendar day (any view mode).
  List<UnifiedTimelineItem> itemsForDay(List<UnifiedTimelineItem> items, DateTime day) {
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return items
        .where((item) => !item.timestamp.isBefore(dayStart) && item.timestamp.isBefore(dayEnd))
        .toList();
  }

  /// Sunday-based start of week (matches Web MVP `getDay()` behavior).
  DateTime startOfWeek(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    return start.subtract(Duration(days: start.weekday % 7));
  }

  /// Parses a `YYYY-MM-DD` due date into a local [DateTime] at 09:00.
  DateTime _parseDueDate(String dueDate) {
    final parts = dueDate.split('-');
    if (parts.length == 3) {
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final day = int.tryParse(parts[2]);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day, 9);
      }
    }
    // Fallback: try parsing as full ISO, else now+1h.
    final parsed = DateTime.tryParse(dueDate);
    return parsed ?? DateTime.now().add(const Duration(hours: 1));
  }
}
