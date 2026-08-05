import 'base_entity.dart';

class FileEntity extends BaseEntity {
  final String name;
  final int sizeBytes;
  final String mimeType;
  final String extension;
  final String storagePath;
  final String? spaceId;
  final List<String> tags;

  const FileEntity({
    required super.id,
    required this.name,
    this.sizeBytes = 0,
    this.mimeType = 'application/octet-stream',
    required this.extension,
    required this.storagePath,
    this.spaceId,
    this.tags = const [],
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sizeBytes': sizeBytes,
    'mimeType': mimeType,
    'extension': extension,
    'storagePath': storagePath,
    'spaceId': spaceId,
    'tags': tags,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory FileEntity.fromJson(Map<String, dynamic> json) => FileEntity(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'file',
    sizeBytes: json['sizeBytes'] as int? ?? 0,
    mimeType: json['mimeType'] as String? ?? 'application/octet-stream',
    extension: json['extension'] as String? ?? 'bin',
    storagePath: json['storagePath'] as String? ?? '',
    spaceId: json['spaceId'] as String?,
    tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
    updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
  );
}
