import 'package:isar/isar.dart';
import '../../../../domain/entities/file_entity.dart';
import '../../../../domain/repositories/file_repository.dart';
import '../models/file_model.dart';
import '../fast_hash.dart';

class IsarFileRepository implements FileRepository {
  final Isar isar;

  IsarFileRepository(this.isar);

  @override
  Future<List<FileEntity>> getFiles({String? spaceId}) async {
    final models = await isar.fileModels.where().findAll();
    if (models.isEmpty) {
      final defaultFile = FileEntity(
        id: 'file_1',
        name: 'Vysera_Flutter_Migration_Blueprint.pdf',
        sizeBytes: 1542000,
        mimeType: 'application/pdf',
        extension: 'pdf',
        storagePath: '/docs/blueprint.pdf',
        spaceId: 'spc_q4_strategy',
        tags: const ['blueprint', 'document'],
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        updatedAt: DateTime.now(),
      );
      await saveFile(defaultFile);
      return [defaultFile];
    }
    final files = models.map((m) => m.toEntity()).toList();
    if (spaceId == null) return files;
    return files.where((f) => f.spaceId == spaceId).toList();
  }

  @override
  Future<FileEntity?> getFileById(String id) async {
    final model = await isar.fileModels.get(fastHash(id));
    return model?.toEntity();
  }

  @override
  Future<FileEntity> saveFile(FileEntity file) async {
    final model = FileModel.fromEntity(file);
    await isar.writeTxn(() async {
      await isar.fileModels.put(model);
    });
    return file;
  }

  @override
  Future<void> deleteFile(String id) async {
    await isar.writeTxn(() async {
      await isar.fileModels.delete(fastHash(id));
    });
  }
}
