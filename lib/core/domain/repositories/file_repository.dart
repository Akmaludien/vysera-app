import '../entities/file_entity.dart';

abstract class FileRepository {
  Future<List<FileEntity>> getFiles({String? spaceId});
  Future<FileEntity?> getFileById(String id);
  Future<FileEntity> saveFile(FileEntity file);
  Future<void> deleteFile(String id);
}
