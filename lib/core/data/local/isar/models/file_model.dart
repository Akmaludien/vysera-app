import 'package:isar/isar.dart';
import '../../../../domain/entities/file_entity.dart';
import '../fast_hash.dart';

part 'file_model.g.dart';

@collection
class FileModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String name;
  final int sizeBytes;
  final String mimeType;
  final String extension;
  final String storagePath;
  final String? spaceId;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  FileModel({
    required this.id,
    required this.name,
    this.sizeBytes = 0,
    this.mimeType = 'application/octet-stream',
    required this.extension,
    required this.storagePath,
    this.spaceId,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory FileModel.fromEntity(FileEntity entity) {
    return FileModel(
      id: entity.id,
      name: entity.name,
      sizeBytes: entity.sizeBytes,
      mimeType: entity.mimeType,
      extension: entity.extension,
      storagePath: entity.storagePath,
      spaceId: entity.spaceId,
      tags: entity.tags,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  FileEntity toEntity() {
    return FileEntity(
      id: id,
      name: name,
      sizeBytes: sizeBytes,
      mimeType: mimeType,
      extension: extension,
      storagePath: storagePath,
      spaceId: spaceId,
      tags: tags,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
