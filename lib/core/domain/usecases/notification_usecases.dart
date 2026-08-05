import '../../../shared/result.dart';
import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

class GetPendingNotificationsUseCase {
  final NotificationRepository repository;
  GetPendingNotificationsUseCase(this.repository);

  Future<Result<List<NotificationEntity>, Exception>> execute({String? spaceId}) async {
    try {
      final list = await repository.getPendingNotifications(spaceId: spaceId);
      return Result.success(list);
    } catch (e) {
      return Result.failure(Exception('Failed to get notifications: $e'));
    }
  }
}

class ScheduleNotificationUseCase {
  final NotificationRepository repository;
  ScheduleNotificationUseCase(this.repository);

  Future<Result<NotificationEntity, Exception>> execute(NotificationEntity notification) async {
    try {
      final scheduled = await repository.scheduleNotification(notification);
      return Result.success(scheduled);
    } catch (e) {
      return Result.failure(Exception('Failed to schedule notification: $e'));
    }
  }
}

class DismissNotificationUseCase {
  final NotificationRepository repository;
  DismissNotificationUseCase(this.repository);

  Future<Result<void, Exception>> execute(String id) async {
    try {
      await repository.dismissNotification(id);
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to dismiss notification: $e'));
    }
  }

  Future<Result<void, Exception>> dismissAll() async {
    try {
      await repository.dismissAllNotifications();
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to dismiss all notifications: $e'));
    }
  }
}

class MarkNotificationReadUseCase {
  final NotificationRepository repository;
  MarkNotificationReadUseCase(this.repository);

  Future<Result<NotificationEntity, Exception>> execute(String id) async {
    try {
      final updated = await repository.markNotificationRead(id);
      return Result.success(updated);
    } catch (e) {
      return Result.failure(Exception('Failed to mark notification as read: $e'));
    }
  }
}
