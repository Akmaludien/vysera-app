import 'package:isar/isar.dart';
import '../../../../domain/entities/activity_entity.dart';
import '../fast_hash.dart';

part 'activity_model.g.dart';

@collection
class ActivityModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String title;
  final String description;

  @enumerated
  final ActivityType type;

  @enumerated
  final ActivityTargetType targetType;

  final String? spaceId;
  final DateTime timestamp;
  final DateTime createdAt;
  final DateTime updatedAt;

  ActivityModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.targetType,
    this.spaceId,
    required this.timestamp,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ActivityModel.fromEntity(ActivityEntity entity) {
    return ActivityModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      type: entity.type,
      targetType: entity.targetType,
      spaceId: entity.spaceId,
      timestamp: entity.timestamp,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  ActivityEntity toEntity() {
    return ActivityEntity(
      id: id,
      title: title,
      description: description,
      type: type,
      targetType: targetType,
      spaceId: spaceId,
      timestamp: timestamp,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
