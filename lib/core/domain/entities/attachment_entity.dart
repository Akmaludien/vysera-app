import 'base_entity.dart';

class AttachmentEntity extends BaseEntity {
  final String fileId;
  final String targetType; // 'note' | 'task' | 'space'
  final String targetId;
  final String? spaceId;

  const AttachmentEntity({
    required super.id,
    required this.fileId,
    required this.targetType,
    required this.targetId,
    this.spaceId,
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileId': fileId,
    'targetType': targetType,
    'targetId': targetId,
    'spaceId': spaceId,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory AttachmentEntity.fromJson(Map<String, dynamic> json) => AttachmentEntity(
    id: json['id'] as String,
    fileId: json['fileId'] as String,
    targetType: json['targetType'] as String? ?? 'note',
    targetId: json['targetId'] as String,
    spaceId: json['spaceId'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
    updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
  );
}
