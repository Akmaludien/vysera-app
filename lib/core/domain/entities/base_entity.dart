/// Base class for all domain entities in Vysera.
abstract class BaseEntity {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BaseEntity({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
  });
}
