import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/note_entity.dart';
import '../../../core/domain/usecases/note_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';

final createNoteUseCaseProvider = Provider((ref) => CreateNoteUseCase(ref.watch(noteRepoProvider)));
final updateNoteUseCaseProvider = Provider((ref) => UpdateNoteUseCase(ref.watch(noteRepoProvider)));
final deleteNoteUseCaseProvider = Provider((ref) => DeleteNoteUseCase(ref.watch(noteRepoProvider)));

class NotesState {
  final List<NoteEntity> notes;
  final NoteEntity? selectedNote;
  final String searchQuery;
  final String selectedTag; // 'all' or tag name
  final bool isLoading;
  final String? error;

  const NotesState({
    this.notes = const [],
    this.selectedNote,
    this.searchQuery = '',
    this.selectedTag = 'all',
    this.isLoading = false,
    this.error,
  });

  List<NoteEntity> get filteredNotes {
    final filtered = notes.where((n) {
      final matchesSearch = n.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          n.content.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesTag = selectedTag == 'all' || n.tags.contains(selectedTag);
      return matchesSearch && matchesTag;
    }).toList();

    // Pinned notes always at top
    filtered.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return filtered;
  }

  Set<String> get availableTags {
    final tags = <String>{};
    for (final n in notes) {
      tags.addAll(n.tags);
    }
    return tags;
  }

  NotesState copyWith({
    List<NoteEntity>? notes,
    NoteEntity? selectedNote,
    String? searchQuery,
    String? selectedTag,
    bool? isLoading,
    String? error,
  }) {
    return NotesState(
      notes: notes ?? this.notes,
      selectedNote: selectedNote ?? this.selectedNote,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTag: selectedTag ?? this.selectedTag,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class NotesNotifier extends StateNotifier<NotesState> {
  final Ref ref;

  NotesNotifier(this.ref) : super(const NotesState()) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);
    final getUseCase = ref.read(getNotesUseCaseProvider);

    final res = await getUseCase.execute(spaceId: activeSpace?.id);

    if (res.isSuccess) {
      final list = res.valueOrNull ?? [];
      state = state.copyWith(
        notes: list,
        selectedNote: list.isNotEmpty ? list.first : null,
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
  }

  void selectNote(NoteEntity note) {
    state = state.copyWith(selectedNote: note);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSelectedTag(String tag) {
    state = state.copyWith(selectedTag: tag);
  }

  Future<bool> createNote({
    required String title,
    required String content,
    List<String> tags = const [],
    bool isPinned = false,
  }) async {
    final activeSpace = ref.read(activeSpaceProvider);
    final createUseCase = ref.read(createNoteUseCaseProvider);

    final newNote = NoteEntity(
      id: 'note_${DateTime.now().millisecondsSinceEpoch}',
      title: title.isEmpty ? 'Untitled Note' : title,
      content: content,
      spaceId: activeSpace?.id,
      tags: tags,
      isPinned: isPinned,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final res = await createUseCase.execute(newNote);
    if (res.isSuccess) {
      await loadNotes();
      state = state.copyWith(selectedNote: newNote);
      return true;
    }
    return false;
  }

  Future<bool> updateNote(NoteEntity note) async {
    final updateUseCase = ref.read(updateNoteUseCaseProvider);
    final res = await updateUseCase.execute(note);
    if (res.isSuccess) {
      await loadNotes();
      state = state.copyWith(selectedNote: note);
      return true;
    }
    return false;
  }

  Future<bool> togglePinNote(NoteEntity note) async {
    final updated = NoteEntity(
      id: note.id,
      title: note.title,
      content: note.content,
      spaceId: note.spaceId,
      tags: note.tags,
      isPinned: !note.isPinned,
      createdAt: note.createdAt,
      updatedAt: DateTime.now(),
    );
    return updateNote(updated);
  }

  Future<bool> deleteNote(String noteId) async {
    final deleteUseCase = ref.read(deleteNoteUseCaseProvider);
    final res = await deleteUseCase.execute(noteId);
    if (res.isSuccess) {
      await loadNotes();
      return true;
    }
    return false;
  }
}

final notesNotifierProvider = StateNotifierProvider<NotesNotifier, NotesState>((ref) {
  return NotesNotifier(ref);
});
