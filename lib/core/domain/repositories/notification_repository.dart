import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<List<NotificationEntity>> getPendingNotifications({String? spaceId});
  Future<NotificationEntity> scheduleNotification(NotificationEntity notification);
  Future<void> dismissNotification(String id);
  Future<void> dismissAllNotifications();
  Future<NotificationEntity> markNotificationRead(String id);
}
