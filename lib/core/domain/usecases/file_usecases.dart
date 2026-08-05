import '../../../shared/result.dart';
import '../entities/file_entity.dart';
import '../repositories/file_repository.dart';

class GetFilesUseCase {
  final FileRepository repository;
  GetFilesUseCase(this.repository);

  Future<Result<List<FileEntity>, Exception>> execute({String? spaceId}) async {
    try {
      final files = await repository.getFiles(spaceId: spaceId);
      return Result.success(files);
    } catch (e) {
      return Result.failure(Exception('Failed to get files: $e'));
    }
  }
}

class SaveFileUseCase {
  final FileRepository repository;
  SaveFileUseCase(this.repository);

  Future<Result<FileEntity, Exception>> execute(FileEntity file) async {
    try {
      final saved = await repository.saveFile(file);
      return Result.success(saved);
    } catch (e) {
      return Result.failure(Exception('Failed to save file: $e'));
    }
  }
}

class DeleteFileUseCase {
  final FileRepository repository;
  DeleteFileUseCase(this.repository);

  Future<Result<void, Exception>> execute(String fileId) async {
    try {
      await repository.deleteFile(fileId);
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to delete file: $e'));
    }
  }
}
