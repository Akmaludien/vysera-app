import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/activity_entity.dart';
import 'package:vysera/core/domain/entities/calendar_event_entity.dart';
import 'package:vysera/core/domain/entities/notification_entity.dart';
import 'package:vysera/core/domain/entities/task_entity.dart';
import 'package:vysera/features/calendar/engine/calendar_timeline_builder.dart';
import 'package:vysera/features/calendar/models/unified_timeline_item.dart';

/// Behavioral verification for the Calendar Engine (Unified Timeline builder).
/// Mirrors the Web MVP CalendarService.buildUnifiedTimeline contract.
void main() {
  const builder = CalendarTimelineBuilder();

  final now = DateTime(2025, 1, 15, 10, 0); // Wednesday, Jan 15 2025
  final event = CalendarEventEntity(
    id: 'e1',
    title: 'Q4 Sync',
    description: 'Review progress',
    spaceId: 'spc_1',
    startTime: now,
    endTime: now.add(const Duration(hours: 1)),
    isAllDay: false,
    location: 'Google Meet',
    createdAt: now,
    updatedAt: now,
  );
  final task = TaskEntity(
    id: 't1',
    title: 'Ship milestone',
    description: '',
    spaceId: 'spc_1',
    status: TaskStatus.todo,
    priority: TaskPriority.high,
    dueDate: '2025-01-15',
    createdAt: now,
    updatedAt: now,
  );
  final noDueTask = TaskEntity(
    id: 't2',
    title: 'No due date',
    description: '',
    spaceId: 'spc_1',
    dueDate: null,
    createdAt: now,
    updatedAt: now,
  );
  final activity = ActivityEntity(
    id: 'a1',
    title: 'Created note',
    description: 'New note added',
    type: ActivityType.create,
    targetType: ActivityTargetType.note,
    spaceId: 'spc_1',
    timestamp: now,
    createdAt: now,
    updatedAt: now,
  );
  final notification = NotificationEntity(
    id: 'n1',
    title: 'Reminder',
    message: 'Call John',
    type: NotificationType.taskDue,
    priority: NotificationPriority.high,
    status: NotificationStatus.delivered,
    isRead: false,
    spaceId: 'spc_1',
    createdAt: now,
    updatedAt: now,
  );

  test('buildUnifiedTimeline merges all 4 sources without duplication', () {
    final items = builder.buildUnifiedTimeline(
      events: [event],
      tasks: [task, noDueTask],
      activities: [activity],
      notifications: [notification],
      spaceId: null,
      viewMode: CalendarViewMode.agenda,
      targetDate: now,
    );

    // event(1) + task with due(1) + activity(1) + notification(1) = 4
    expect(items.length, 4);
    // noDueTask is excluded (no due date)
    expect(items.where((i) => i.id == 'timeline_task_t2'), isEmpty);

    // source types present
    expect(items.where((i) => i.sourceType == UnifiedTimelineSourceType.calendarEvent).length, 1);
    expect(items.where((i) => i.sourceType == UnifiedTimelineSourceType.taskDue).length, 1);
    expect(items.where((i) => i.sourceType == UnifiedTimelineSourceType.activity).length, 1);
    expect(items.where((i) => i.sourceType == UnifiedTimelineSourceType.notification).length, 1);

    // raw entities are referenced, not duplicated
    final eventItem = items.firstWhere((i) => i.sourceType == UnifiedTimelineSourceType.calendarEvent);
    expect(identical(eventItem.rawEntity, event), isTrue);

    // ID prefix contract
    expect(items.map((i) => i.id).toSet(), {
      'timeline_event_e1',
      'timeline_task_t1',
      'timeline_act_a1',
      'timeline_notif_n1',
    });
  });

  test('spaceId filtering scopes unified timeline to active space', () {
    final otherEvent = CalendarEventEntity(
      id: 'e2',
      title: 'Other space',
      description: '',
      spaceId: 'spc_other',
      startTime: now,
      endTime: now.add(const Duration(hours: 1)),
      createdAt: now,
      updatedAt: now,
    );

    final items = builder.buildUnifiedTimeline(
      events: [event, otherEvent],
      tasks: [task],
      activities: [activity],
      notifications: [notification],
      spaceId: 'spc_1',
      viewMode: CalendarViewMode.agenda,
      targetDate: now,
    );

    expect(items.every((i) => i.spaceId == 'spc_1'), isTrue);
    expect(items.length, 4);
  });

  test('chronological sort (oldest first) in agenda view', () {
    final later = now.add(const Duration(hours: 3));
    final laterEvent = CalendarEventEntity(
      id: 'e3',
      title: 'Later event',
      description: '',
      startTime: later,
      endTime: later.add(const Duration(hours: 1)),
      createdAt: now,
      updatedAt: now,
    );

    final items = builder.buildUnifiedTimeline(
      events: [laterEvent, event],
      tasks: [task],
      activities: [activity],
      notifications: [notification],
      viewMode: CalendarViewMode.agenda,
      targetDate: now,
    );

    expect(items.first.timestamp.isBefore(items.last.timestamp), isTrue);
  });

  test('today view filters to target date only', () {
    final tomorrowEvent = CalendarEventEntity(
      id: 'e4',
      title: 'Tomorrow',
      description: '',
      startTime: now.add(const Duration(days: 1)),
      endTime: now.add(const Duration(days: 1, hours: 1)),
      createdAt: now,
      updatedAt: now,
    );

    final items = builder.buildUnifiedTimeline(
      events: [event, tomorrowEvent],
      tasks: const [],
      activities: const [],
      notifications: const [],
      viewMode: CalendarViewMode.today,
      targetDate: now,
    );

    expect(items.length, 1);
    expect(items.first.id, 'timeline_event_e1');
  });

  test('week view includes items within the week range', () {
    final midWeek = DateTime(2025, 1, 15, 12, 0); // Wed
    final saturday = DateTime(2025, 1, 18, 9, 0); // Sat (same week, inclusive end)
    final nextMonday = DateTime(2025, 1, 20, 9, 0); // Mon (next week)

    final items = builder.buildUnifiedTimeline(
      events: [
        CalendarEventEntity(
          id: 'e5',
          title: 'Mid week',
          description: '',
          startTime: midWeek,
          endTime: midWeek.add(const Duration(hours: 1)),
          createdAt: now,
          updatedAt: now,
        ),
        CalendarEventEntity(
          id: 'e6',
          title: 'Sat week',
          description: '',
          startTime: saturday,
          endTime: saturday.add(const Duration(hours: 1)),
          createdAt: now,
          updatedAt: now,
        ),
        CalendarEventEntity(
          id: 'e7',
          title: 'Next Monday',
          description: '',
          startTime: nextMonday,
          endTime: nextMonday.add(const Duration(hours: 1)),
          createdAt: now,
          updatedAt: now,
        ),
      ],
      viewMode: CalendarViewMode.week,
      targetDate: midWeek,
    );

    expect(items.map((i) => i.id).toSet(), {'timeline_event_e5', 'timeline_event_e6'});
  });

  test('month view filters to month range', () {
    final jan15 = DateTime(2025, 1, 15);
    final feb1 = DateTime(2025, 2, 1);

    final items = builder.buildUnifiedTimeline(
      events: [
        CalendarEventEntity(
          id: 'e8',
          title: 'Jan event',
          description: '',
          startTime: jan15,
          endTime: jan15.add(const Duration(hours: 1)),
          createdAt: now,
          updatedAt: now,
        ),
        CalendarEventEntity(
          id: 'e9',
          title: 'Feb event',
          description: '',
          startTime: feb1,
          endTime: feb1.add(const Duration(hours: 1)),
          createdAt: now,
          updatedAt: now,
        ),
      ],
      viewMode: CalendarViewMode.month,
      targetDate: jan15,
    );

    expect(items.map((i) => i.id).toSet(), {'timeline_event_e8'});
  });

  test('itemsForDay returns only items on that day', () {
    final day = DateTime(2025, 1, 15);
    final items = builder.itemsForDay(
      [
        UnifiedTimelineItem(
          id: 'x1',
          sourceType: UnifiedTimelineSourceType.calendarEvent,
          title: 'Today',
          timestamp: DateTime(2025, 1, 15, 8, 0),
        ),
        UnifiedTimelineItem(
          id: 'x2',
          sourceType: UnifiedTimelineSourceType.calendarEvent,
          title: 'Tomorrow',
          timestamp: DateTime(2025, 1, 16, 8, 0),
        ),
      ],
      day,
    );

    expect(items.length, 1);
    expect(items.first.id, 'x1');
  });
}
