import 'package:isar/isar.dart';
import '../../../../domain/entities/note_entity.dart';
import '../../../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';
import '../fast_hash.dart';

class IsarNoteRepository implements NoteRepository {
  final Isar isar;

  IsarNoteRepository(this.isar);

  @override
  Future<List<NoteEntity>> getNotes({String? spaceId}) async {
    final models = await isar.noteModels.where().findAll();
    if (models.isEmpty) {
      final defaultNote = NoteEntity(
        id: 'note_1',
        title: 'Vysera Architecture Principles & Clean Contracts',
        content: 'Core domain layer must remain 100% framework-agnostic.',
        spaceId: 'spc_q4_strategy',
        tags: const ['architecture', 'flutter'],
        isPinned: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
      );
      await createNote(defaultNote);
      return [defaultNote];
    }
    final notes = models.map((m) => m.toEntity()).toList();
    if (spaceId == null) return notes;
    return notes.where((n) => n.spaceId == spaceId).toList();
  }

  @override
  Future<NoteEntity?> getNoteById(String id) async {
    final model = await isar.noteModels.get(fastHash(id));
    return model?.toEntity();
  }

  @override
  Future<NoteEntity> createNote(NoteEntity note) async {
    final model = NoteModel.fromEntity(note);
    await isar.writeTxn(() async {
      await isar.noteModels.put(model);
    });
    return note;
  }

  @override
  Future<NoteEntity> updateNote(NoteEntity note) async {
    final model = NoteModel.fromEntity(note);
    await isar.writeTxn(() async {
      await isar.noteModels.put(model);
    });
    return note;
  }

  @override
  Future<void> deleteNote(String id) async {
    await isar.writeTxn(() async {
      await isar.noteModels.delete(fastHash(id));
    });
  }
}
