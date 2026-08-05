import '../../../core/domain/entities/note_entity.dart';

class NotesNotifier {
  final List<NoteEntity> _notes = [];

  List<NoteEntity> getNotes() => List.unmodifiable(_notes);

  void addNote(NoteEntity note) {
    _notes.add(note);
  }
}
