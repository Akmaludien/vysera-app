import '../../../shared/result.dart';
import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class GetNotesUseCase {
  final NoteRepository repository;
  GetNotesUseCase(this.repository);

  Future<Result<List<NoteEntity>, Exception>> execute({String? spaceId}) async {
    try {
      final notes = await repository.getNotes(spaceId: spaceId);
      return Result.success(notes);
    } catch (e) {
      return Result.failure(Exception('Failed to get notes: $e'));
    }
  }
}

class CreateNoteUseCase {
  final NoteRepository repository;
  CreateNoteUseCase(this.repository);

  Future<Result<NoteEntity, Exception>> execute(NoteEntity note) async {
    try {
      final created = await repository.createNote(note);
      return Result.success(created);
    } catch (e) {
      return Result.failure(Exception('Failed to create note: $e'));
    }
  }
}

class UpdateNoteUseCase {
  final NoteRepository repository;
  UpdateNoteUseCase(this.repository);

  Future<Result<NoteEntity, Exception>> execute(NoteEntity note) async {
    try {
      final updated = await repository.updateNote(note);
      return Result.success(updated);
    } catch (e) {
      return Result.failure(Exception('Failed to update note: $e'));
    }
  }
}

class DeleteNoteUseCase {
  final NoteRepository repository;
  DeleteNoteUseCase(this.repository);

  Future<Result<void, Exception>> execute(String noteId) async {
    try {
      await repository.deleteNote(noteId);
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to delete note: $e'));
    }
  }
}
