import 'package:isar/isar.dart';
import '../../../../domain/entities/notification_entity.dart';
import '../fast_hash.dart';

part 'notification_model.g.dart';

@collection
class NotificationModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String title;
  final String message;

  @enumerated
  final NotificationType type;

  @enumerated
  final NotificationPriority priority;

  @enumerated
  final NotificationStatus status;

  final bool isRead;
  final String? spaceId;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.priority = NotificationPriority.medium,
    this.status = NotificationStatus.delivered,
    this.isRead = false,
    this.spaceId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationModel.fromEntity(NotificationEntity entity) {
    return NotificationModel(
      id: entity.id,
      title: entity.title,
      message: entity.message,
      type: entity.type,
      priority: entity.priority,
      status: entity.status,
      isRead: entity.isRead,
      spaceId: entity.spaceId,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  NotificationEntity toEntity() {
    return NotificationEntity(
      id: id,
      title: title,
      message: message,
      type: type,
      priority: priority,
      status: status,
      isRead: isRead,
      spaceId: spaceId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
