import 'package:isar/isar.dart';
import '../../../../domain/entities/space_entity.dart';
import '../fast_hash.dart';

part 'space_model.g.dart';

@collection
class SpaceModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String name;
  final String description;
  final String icon;
  final String color;

  @enumerated
  final SpaceCategory category;

  final bool isFeatured;
  final DateTime createdAt;
  final DateTime updatedAt;

  SpaceModel({
    required this.id,
    required this.name,
    this.description = '',
    this.icon = '🚀',
    this.color = '#4F46E5',
    this.category = SpaceCategory.work,
    this.isFeatured = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SpaceModel.fromEntity(SpaceEntity entity) {
    return SpaceModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      icon: entity.icon,
      color: entity.color,
      category: entity.category,
      isFeatured: entity.isFeatured,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  SpaceEntity toEntity() {
    return SpaceEntity(
      id: id,
      name: name,
      description: description,
      icon: icon,
      color: color,
      category: category,
      isFeatured: isFeatured,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
