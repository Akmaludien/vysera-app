import '../../domain/repositories/note_repository.dart';
import 'hermes_tool_interface.dart';

class SummarizeNotesTool implements HermesTool {
  final NoteRepository noteRepo;

  SummarizeNotesTool(this.noteRepo);

  @override
  String get name => 'SummarizeNotesTool';

  @override
  String get description => 'Summarizes key points across workspace notes.';

  @override
  Map<String, dynamic> get parameters => {
        'category': 'String? (Optional category filter)',
      };

  @override
  Future<dynamic> execute(Map<String, dynamic> args) async {
    final category = args['category'] as String?;
    final notes = await noteRepo.getNotes();

    final filtered = category != null
        ? notes.where((n) => n.tags.any((t) => t.toLowerCase() == category.toLowerCase())).toList()
        : notes;

    final summary = filtered.map((n) => '${n.title}: ${n.content.length > 50 ? '${n.content.substring(0, 50)}...' : n.content}').join('\n');
    return {'status': 'success', 'notesCount': filtered.length, 'summary': summary};
  }
}
