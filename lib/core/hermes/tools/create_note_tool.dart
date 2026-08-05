import '../../domain/repositories/note_repository.dart';
import '../../domain/entities/note_entity.dart';
import 'hermes_tool_interface.dart';

class CreateNoteTool implements HermesTool {
  final NoteRepository noteRepo;

  CreateNoteTool(this.noteRepo);

  @override
  String get name => 'CreateNoteTool';

  @override
  String get description => 'Creates a new note document in the workspace.';

  @override
  Map<String, dynamic> get parameters => {
        'title': 'String (Note title)',
        'content': 'String (Note content)',
        'category': 'String? (Category tag)',
      };

  @override
  Future<dynamic> execute(Map<String, dynamic> args) async {
    final title = args['title'] as String? ?? 'Untitled Note';
    final content = args['content'] as String? ?? '';
    final category = args['category'] as String? ?? 'General';

    final newNote = NoteEntity(
      id: 'note_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      content: content,
      tags: [category],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final created = await noteRepo.createNote(newNote);
    return {'status': 'success', 'noteId': created.id, 'title': created.title};
  }
}
