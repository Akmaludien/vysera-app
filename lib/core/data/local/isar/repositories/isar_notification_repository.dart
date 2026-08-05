import 'package:isar/isar.dart';
import '../../../../domain/entities/notification_entity.dart';
import '../../../../domain/repositories/notification_repository.dart';
import '../models/notification_model.dart';
import '../fast_hash.dart';

class IsarNotificationRepository implements NotificationRepository {
  final Isar isar;

  IsarNotificationRepository(this.isar);

  @override
  Future<List<NotificationEntity>> getPendingNotifications({String? spaceId}) async {
    final models = await isar.notificationModels.where().findAll();
    if (models.isEmpty) {
      final defaultNotif = NotificationEntity(
        id: 'notif_1',
        title: 'Task Due Warning',
        message: 'Finalize Flutter Today Dashboard Bento Grid is due today.',
        type: NotificationType.taskDue,
        priority: NotificationPriority.urgent,
        status: NotificationStatus.delivered,
        isRead: false,
        spaceId: 'spc_q4_strategy',
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
        updatedAt: DateTime.now(),
      );
      await scheduleNotification(defaultNotif);
      return [defaultNotif];
    }
    final notifs = models.map((m) => m.toEntity()).toList();
    final active = notifs.where((n) => n.status != NotificationStatus.dismissed).toList();
    if (spaceId == null) return active;
    return active.where((n) => n.spaceId == spaceId).toList();
  }

  @override
  Future<NotificationEntity> scheduleNotification(NotificationEntity notification) async {
    final model = NotificationModel.fromEntity(notification);
    await isar.writeTxn(() async {
      await isar.notificationModels.put(model);
    });
    return notification;
  }

  @override
  Future<void> dismissNotification(String id) async {
    final model = await isar.notificationModels.get(fastHash(id));
    if (model != null) {
      final updatedEntity = model.toEntity().copyWith(status: NotificationStatus.dismissed);
      final updatedModel = NotificationModel.fromEntity(updatedEntity);
      await isar.writeTxn(() async {
        await isar.notificationModels.put(updatedModel);
      });
    }
  }

  @override
  Future<void> dismissAllNotifications() async {
    final pending = await getPendingNotifications();
    for (final notif in pending) {
      await dismissNotification(notif.id);
    }
  }

  @override
  Future<NotificationEntity> markNotificationRead(String id) async {
    final model = await isar.notificationModels.get(fastHash(id));
    if (model != null) {
      final updatedEntity = model.toEntity().copyWith(isRead: true);
      final updatedModel = NotificationModel.fromEntity(updatedEntity);
      await isar.writeTxn(() async {
        await isar.notificationModels.put(updatedModel);
      });
      return updatedEntity;
    }
    throw Exception('Notification not found');
  }
}
