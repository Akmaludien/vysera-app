import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/activity_entity.dart';
import 'package:vysera/core/domain/entities/file_entity.dart';
import 'package:vysera/core/domain/entities/notification_entity.dart';
import 'package:vysera/core/domain/repositories/activity_repository.dart';
import 'package:vysera/core/domain/repositories/file_repository.dart';
import 'package:vysera/core/domain/repositories/notification_repository.dart';
import 'package:vysera/core/domain/usecases/activity_usecases.dart';
import 'package:vysera/core/domain/usecases/file_usecases.dart';
import 'package:vysera/core/domain/usecases/notification_usecases.dart';
import 'package:vysera/features/activity/providers/activity_providers.dart';
import 'package:vysera/features/files/providers/files_providers.dart';
import 'package:vysera/features/files/screens/files_screen.dart';
import 'package:vysera/features/notifications/providers/notification_providers.dart';

// --- In-memory fake repositories (test doubles) ---

class FakeFileRepository implements FileRepository {
  final List<FileEntity> files;
  FakeFileRepository(this.files);

  @override
  Future<List<FileEntity>> getFiles({String? spaceId}) async {
    if (spaceId == null) return files;
    return files.where((f) => f.spaceId == spaceId).toList();
  }

  @override
  Future<FileEntity?> getFileById(String id) async =>
      files.where((f) => f.id == id).firstOrNull;

  @override
  Future<FileEntity> saveFile(FileEntity file) async {
    final idx = files.indexWhere((f) => f.id == file.id);
    if (idx != -1) {
      files[idx] = file;
    } else {
      files.add(file);
    }
    return file;
  }

  @override
  Future<void> deleteFile(String id) async {
    files.removeWhere((f) => f.id == id);
  }
}

class FakeActivityRepository implements ActivityRepository {
  final List<ActivityEntity> activities;
  FakeActivityRepository(this.activities);

  @override
  Future<List<ActivityEntity>> getTimeline({String? spaceId}) async => activities;

  @override
  Future<ActivityEntity> logActivity(ActivityEntity activity) async {
    activities.add(activity);
    return activity;
  }

  @override
  Future<void> clearActivityHistory() async => activities.clear();
}

class FakeNotificationRepository implements NotificationRepository {
  final List<NotificationEntity> notifications;
  FakeNotificationRepository(this.notifications);

  @override
  Future<List<NotificationEntity>> getPendingNotifications({String? spaceId}) async => notifications;

  @override
  Future<NotificationEntity> scheduleNotification(NotificationEntity notification) async {
    notifications.add(notification);
    return notification;
  }

  @override
  Future<void> dismissNotification(String id) async =>
      notifications.removeWhere((n) => n.id == id);

  @override
  Future<void> dismissAllNotifications() async => notifications.clear();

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
    final files = [
      FileEntity(
        id: 'f1',
        name: 'Blueprint.pdf',
        sizeBytes: 1542000,
        mimeType: 'application/pdf',
        extension: 'pdf',
        storagePath: '/docs/blueprint.pdf',
        tags: const ['blueprint', 'document'],
        createdAt: now,
        updatedAt: now,
      ),
      FileEntity(
        id: 'f2',
        name: 'Hero_Image.png',
        sizeBytes: 2048000,
        mimeType: 'image/png',
        extension: 'png',
        storagePath: '/assets/hero.png',
        tags: const ['design', 'asset'],
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
    ];

    return ProviderScope(
      overrides: [
        getFilesUseCaseProvider.overrideWithValue(GetFilesUseCase(FakeFileRepository(files))),
        logActivityUseCaseProvider.overrideWithValue(LogActivityUseCase(FakeActivityRepository([]))),
        scheduleNotificationUseCaseProvider
            .overrideWithValue(ScheduleNotificationUseCase(FakeNotificationRepository([]))),
      ],
      child: const MaterialApp(
        home: Scaffold(body: FilesScreen()),
      ),
    );
  }

  testWidgets('Files Screen renders file cards with metadata', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('📁 Files & Assets Manager'), findsOneWidget);
    expect(find.text('Blueprint.pdf'), findsOneWidget);
    expect(find.text('Hero_Image.png'), findsOneWidget);
    // Size formatted
    expect(find.textContaining('1.47 MB'), findsWidgets);
    expect(find.textContaining('1.95 MB'), findsWidgets);
    // Extension badge
    expect(find.text('.PDF'), findsWidgets);
    expect(find.text('.PNG'), findsWidgets);
  });

  testWidgets('Files Screen filters by category (Images)', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('🖼️ Images'));
    await tester.pumpAndSettle();

    expect(find.text('Hero_Image.png'), findsOneWidget);
    expect(find.text('Blueprint.pdf'), findsNothing);
  });

  testWidgets('Files Screen search filters in realtime', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Blueprint');
    await tester.pumpAndSettle();

    expect(find.text('Blueprint.pdf'), findsOneWidget);
    expect(find.text('Hero_Image.png'), findsNothing);
  });

  testWidgets('Files Screen sorts by Name A→Z', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Open the sort dropdown by tapping the DropdownButtonFormField.
    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name A→Z').last);
    await tester.pumpAndSettle();

    // Blueprint.pdf < Hero_Image.png alphabetically → Blueprint is leftmost in grid.
    final blueprintX = tester.getTopLeft(find.text('Blueprint.pdf')).dx;
    final heroX = tester.getTopLeft(find.text('Hero_Image.png')).dx;
    expect(blueprintX, lessThan(heroX));
  });
}
