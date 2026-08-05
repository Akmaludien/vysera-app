import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/note_entity.dart';

class NotesState {
  final List<NoteEntity> notes;
  final NoteEntity? selectedNote;
  final String? selectedTag;
  final bool isLoading;
  final String? error;
  final String searchQuery;

  const NotesState({
    this.notes = const [],
    this.selectedNote,
    this.selectedTag,
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
  });

  List<String> get availableTags {
    final all = <String>{};
    for (final note in notes) {
      all.addAll(note.tags);
    }
    return all.toList();
  }

  List<NoteEntity> get filteredNotes {
    var result = notes;
    if (selectedTag != null && selectedTag!.isNotEmpty) {
      result = result.where((n) => n.tags.contains(selectedTag)).toList();
    }
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result.where((n) {
        return n.title.toLowerCase().contains(q) || n.content.toLowerCase().contains(q);
      }).toList();
    }
    return result;
  }

  NotesState copyWith({
    List<NoteEntity>? notes,
    NoteEntity? selectedNote,
    String? selectedTag,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    return NotesState(
      notes: notes ?? this.notes,
      selectedNote: selectedNote ?? this.selectedNote,
      selectedTag: selectedTag ?? this.selectedTag,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class NotesNotifier extends StateNotifier<NotesState> {
  NotesNotifier() : super(const NotesState());

  void loadNotes() {
    state = state.copyWith(isLoading: false);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSelectedTag(String? tag) {
    state = state.copyWith(selectedTag: tag);
  }

  void selectNote(NoteEntity? note) {
    state = state.copyWith(selectedNote: note);
  }

  Future<void> addNote(NoteEntity note) async {
    state = state.copyWith(notes: [...state.notes, note]);
  }

  Future<void> createNote(NoteEntity note) async {
    await addNote(note);
  }

  Future<void> updateNote(NoteEntity note) async {
    final updated = state.notes.map((n) => n.id == note.id ? note : n).toList();
    state = state.copyWith(notes: updated);
  }

  Future<void> deleteNote(String noteId) async {
    state = state.copyWith(notes: state.notes.where((n) => n.id != noteId).toList());
  }

  Future<void> togglePin(String noteId) async {
    final updated = state.notes.map((n) {
      if (n.id == noteId) {
        return n.copyWith(isPinned: !n.isPinned);
      }
      return n;
    }).toList();
    state = state.copyWith(notes: updated);
  }

  Future<void> togglePinNote(String noteId) async {
    await togglePin(noteId);
  }
}

final notesNotifierProvider = StateNotifierProvider<NotesNotifier, NotesState>((ref) {
  return NotesNotifier();
});
