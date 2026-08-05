import 'base_entity.dart';

enum ActivityType { create, update, delete, complete, pin, upload, aiAction }
enum ActivityTargetType { space, note, task, file, calendar, ai }

class ActivityEntity extends BaseEntity {
  final String title;
  final String description;
  final ActivityType type;
  final ActivityTargetType targetType;
  final String? spaceId;
  final DateTime timestamp;

  const ActivityEntity({
    required super.id,
    required this.title,
    required this.description,
    required this.type,
    required this.targetType,
    this.spaceId,
    required this.timestamp,
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'type': type.name,
        'targetType': targetType.name,
        'spaceId': spaceId,
        'timestamp': timestamp.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ActivityEntity.fromJson(Map<String, dynamic> json) => ActivityEntity(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        type: ActivityType.values.firstWhere((e) => e.name == json['type'], orElse: () => ActivityType.create),
        targetType: ActivityTargetType.values.firstWhere((e) => e.name == json['targetType'], orElse: () => ActivityTargetType.space),
        spaceId: json['spaceId'] as String?,
        timestamp: DateTime.parse(json['timestamp'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
