import 'base_entity.dart';

enum NotificationType { taskDue, calendarEvent, aiSuggestion, system }
enum NotificationPriority { low, medium, high, urgent }
enum NotificationStatus { pending, delivered, dismissed }

class NotificationEntity extends BaseEntity {
  final String title;
  final String message;
  final NotificationType type;
  final NotificationPriority priority;
  final NotificationStatus status;
  final bool isRead;
  final String? spaceId;

  const NotificationEntity({
    required super.id,
    required this.title,
    required this.message,
    required this.type,
    this.priority = NotificationPriority.medium,
    this.status = NotificationStatus.delivered,
    this.isRead = false,
    this.spaceId,
    required super.createdAt,
    required super.updatedAt,
  });

  NotificationEntity copyWith({
    String? title,
    String? message,
    NotificationType? type,
    NotificationPriority? priority,
    NotificationStatus? status,
    bool? isRead,
    String? spaceId,
    DateTime? updatedAt,
  }) {
    return NotificationEntity(
      id: id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      isRead: isRead ?? this.isRead,
      spaceId: spaceId ?? this.spaceId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type.name,
        'priority': priority.name,
        'status': status.name,
        'isRead': isRead,
        'spaceId': spaceId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NotificationEntity.fromJson(Map<String, dynamic> json) => NotificationEntity(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        type: NotificationType.values.firstWhere((e) => e.name == json['type'], orElse: () => NotificationType.system),
        priority: NotificationPriority.values.firstWhere((e) => e.name == json['priority'], orElse: () => NotificationPriority.medium),
        status: NotificationStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => NotificationStatus.delivered),
        isRead: json['isRead'] as bool? ?? false,
        spaceId: json['spaceId'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
