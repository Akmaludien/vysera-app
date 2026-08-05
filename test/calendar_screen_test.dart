import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/activity_entity.dart';
import 'package:vysera/core/domain/entities/calendar_event_entity.dart';
import 'package:vysera/core/domain/entities/notification_entity.dart';
import 'package:vysera/core/domain/entities/task_entity.dart';
import 'package:vysera/core/domain/repositories/activity_repository.dart';
import 'package:vysera/core/domain/repositories/calendar_repository.dart';
import 'package:vysera/core/domain/repositories/notification_repository.dart';
import 'package:vysera/core/domain/repositories/task_repository.dart';
import 'package:vysera/core/domain/usecases/activity_usecases.dart';
import 'package:vysera/core/domain/usecases/calendar_usecases.dart';
import 'package:vysera/core/domain/usecases/notification_usecases.dart';
import 'package:vysera/core/domain/usecases/task_usecases.dart';
import 'package:vysera/features/activity/providers/activity_providers.dart';
import 'package:vysera/features/calendar/models/unified_timeline_item.dart';
import 'package:vysera/features/calendar/providers/calendar_providers.dart';
import 'package:vysera/features/calendar/screens/calendar_screen.dart';
import 'package:vysera/features/notifications/providers/notification_providers.dart';
import 'package:vysera/features/today/providers/today_dashboard_providers.dart';

// --- In-memory fake repositories (test doubles) ---

class FakeCalendarRepository implements CalendarRepository {
  final List<CalendarEventEntity> events;
  FakeCalendarRepository(this.events);

  @override
  Future<List<CalendarEventEntity>> getEvents({String? spaceId}) async {
    if (spaceId == null) return events;
    return events.where((e) => e.spaceId == spaceId).toList();
  }

  @override
  Future<CalendarEventEntity?> getEventById(String id) async =>
      events.where((e) => e.id == id).firstOrNull;

  @override
  Future<CalendarEventEntity> createEvent(CalendarEventEntity event) async {
    events.add(event);
    return event;
  }

  @override
  Future<CalendarEventEntity> updateEvent(CalendarEventEntity event) async {
    final idx = events.indexWhere((e) => e.id == event.id);
    if (idx != -1) events[idx] = event;
    return event;
  }

  @override
  Future<void> deleteEvent(String id) async {
    events.removeWhere((e) => e.id == id);
  }
}

class FakeTaskRepository implements TaskRepository {
  final List<TaskEntity> tasks;
  FakeTaskRepository(this.tasks);

  @override
  Future<List<TaskEntity>> getTasks({String? spaceId}) async {
    if (spaceId == null) return tasks;
    return tasks.where((t) => t.spaceId == spaceId).toList();
  }

  @override
  Future<TaskEntity?> getTaskById(String id) async =>
      tasks.where((t) => t.id == id).firstOrNull;

  @override
  Future<TaskEntity> createTask(TaskEntity task) async {
    tasks.add(task);
    return task;
  }

  @override
  Future<TaskEntity> updateTask(TaskEntity task) async {
    final idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) tasks[idx] = task;
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
  }
}

class FakeActivityRepository implements ActivityRepository {
  final List<ActivityEntity> activities;
  FakeActivityRepository(this.activities);

  @override
  Future<List<ActivityEntity>> getTimeline({String? spaceId}) async {
    if (spaceId == null) return activities;
    return activities.where((a) => a.spaceId == spaceId).toList();
  }

  @override
  Future<ActivityEntity> logActivity(ActivityEntity activity) async {
    activities.add(activity);
    return activity;
  }

  @override
  Future<void> clearActivityHistory() async {
    activities.clear();
  }
}

class FakeNotificationRepository implements NotificationRepository {
  final List<NotificationEntity> notifications;
  FakeNotificationRepository(this.notifications);

  @override
  Future<List<NotificationEntity>> getPendingNotifications({String? spaceId}) async {
    if (spaceId == null) return notifications;
    return notifications.where((n) => n.spaceId == spaceId).toList();
  }

  @override
  Future<NotificationEntity> scheduleNotification(NotificationEntity notification) async {
    notifications.add(notification);
    return notification;
  }

  @override
  Future<void> dismissNotification(String id) async {
    notifications.removeWhere((n) => n.id == id);
  }

  @override
  Future<void> dismissAllNotifications() async {
    notifications.clear();
  }

  @override
  Future<NotificationEntity> markNotificationRead(String id) async {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      return notifications[idx];
    }
    throw StateError('Notification not found');
  }
}

void main() {
  final now = DateTime(2025, 1, 15, 10, 0);

  Widget buildTestApp() {
    final events = [
      CalendarEventEntity(
        id: 'e1',
        title: 'Q4 Architecture Sync',
        description: 'Review progress',
        spaceId: null,
        startTime: now,
        endTime: now.add(const Duration(hours: 1)),
        location: 'Google Meet',
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final tasks = [
      TaskEntity(
        id: 't1',
        title: 'Ship milestone',
        description: '',
        dueDate: '2025-01-15',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final activities = [
      ActivityEntity(
        id: 'a1',
        title: 'Created note',
        description: 'New note',
        type: ActivityType.create,
        targetType: ActivityTargetType.note,
        timestamp: now,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final notifications = [
      NotificationEntity(
        id: 'n1',
        title: 'Reminder',
        message: 'Call John',
        type: NotificationType.taskDue,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final List<UnifiedTimelineItem> initialItems = [
      UnifiedTimelineItem(id: 'c1', sourceType: UnifiedTimelineSourceType.calendarEvent, title: 'Q4 Architecture Sync', timestamp: now),
      UnifiedTimelineItem(id: 't1', sourceType: UnifiedTimelineSourceType.taskDue, title: 'Task Due: Ship milestone', timestamp: now),
      UnifiedTimelineItem(id: 'a1', sourceType: UnifiedTimelineSourceType.activity, title: 'Created note', timestamp: now),
      UnifiedTimelineItem(id: 'n1', sourceType: UnifiedTimelineSourceType.notification, title: 'Reminder', timestamp: now),
    ];

    return ProviderScope(
      overrides: [
        calendarNotifierProvider.overrideWith((ref) => CalendarNotifier(initialEvents: initialItems)),
        getCalendarTimelineUseCaseProvider
            .overrideWithValue(GetCalendarTimelineUseCase(FakeCalendarRepository(events))),
        getTasksUseCaseProvider
            .overrideWithValue(GetTasksUseCase(FakeTaskRepository(tasks))),
        getTimelineUseCaseProvider
            .overrideWithValue(GetTimelineUseCase(FakeActivityRepository(activities))),
        getPendingNotificationsUseCaseProvider
            .overrideWithValue(GetPendingNotificationsUseCase(FakeNotificationRepository(notifications))),
      ],
      child: const MaterialApp(
        home: Scaffold(body: CalendarScreen()),
      ),
    );
  }

  testWidgets('Calendar Screen renders Unified Timeline with all 4 sources',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildTestApp());
    // Allow the async notifier init + timeline merge to complete.
    await tester.pumpAndSettle();

    // Header present
    expect(find.text('📅 Calendar & Unified Timeline'), findsOneWidget);

    // Unified timeline contains event + task due + activity + notification
    expect(find.text('Q4 Architecture Sync'), findsOneWidget);
    expect(find.text('Ship milestone'), findsNothing); // task due title is prefixed
    expect(find.text('Task Due: Ship milestone'), findsOneWidget);
    expect(find.text('Created note'), findsOneWidget);
    expect(find.text('Reminder'), findsOneWidget);

    // View mode chips present
    expect(find.text('📅 Agenda'), findsOneWidget);
    expect(find.text('🗓️ Month'), findsOneWidget);
  });

  testWidgets('Calendar Screen switches to Month view', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Pin the target date so the assertion is deterministic.
    final container = ProviderScope.containerOf(tester.element(find.byType(CalendarScreen)));
    container.read(calendarNotifierProvider.notifier).setTargetDate(DateTime(2025, 1, 15));
    await tester.pumpAndSettle();

    await tester.tap(find.text('🗓️ Month'));
    await tester.pumpAndSettle();

    // Month header shows current month (appears in both navigator + view header).
    expect(find.text('January 2025'), findsWidgets);
  });

  testWidgets('Calendar Screen shows Day view and navigates', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Pin the target date so the assertion is deterministic.
    final container = ProviderScope.containerOf(tester.element(find.byType(CalendarScreen)));
    container.read(calendarNotifierProvider.notifier).setTargetDate(DateTime(2025, 1, 15));
    await tester.pumpAndSettle();

    await tester.tap(find.text('📆 Day'));
    await tester.pumpAndSettle();

    // Jan 15 2025 is a Wednesday, rendered as "Wed, 15 Jan 2025".
    expect(find.text('Wed, 15 Jan 2025'), findsWidgets);
  });
}
