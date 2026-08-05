import 'base_entity.dart';

enum SpaceCategory { work, personal, study }

class SpaceEntity extends BaseEntity {
  final String name;
  final String description;
  final String icon;
  final String color;
  final SpaceCategory category;
  final bool isFeatured;

  const SpaceEntity({
    required super.id,
    required this.name,
    this.description = '',
    this.icon = '🚀',
    this.color = '#4F46E5',
    this.category = SpaceCategory.work,
    this.isFeatured = false,
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'icon': icon,
    'color': color,
    'category': category.name,
    'isFeatured': isFeatured,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory SpaceEntity.fromJson(Map<String, dynamic> json) => SpaceEntity(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Untitled Space',
    description: json['description'] as String? ?? '',
    icon: json['icon'] as String? ?? '🚀',
    color: json['color'] as String? ?? '#4F46E5',
    category: SpaceCategory.values.firstWhere(
      (e) => e.name == json['category'],
      orElse: () => SpaceCategory.work,
    ),
    isFeatured: json['isFeatured'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
    updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
  );
}
