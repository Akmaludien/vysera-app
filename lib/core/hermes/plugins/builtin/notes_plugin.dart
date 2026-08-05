import '../../../domain/repositories/note_repository.dart';
import '../../tools/hermes_tool_interface.dart';
import '../../tools/create_note_tool.dart';
import '../../tools/summarize_notes_tool.dart';
import '../hermes_plugin.dart';
import '../models/plugin_manifest.dart';
import '../models/plugin_permission.dart';

/// Builtin Notes plugin.
///
/// Exposes [CreateNoteTool] and [SummarizeNotesTool] for note creation and
/// summarization across the workspace.
class NotesPlugin extends HermesPlugin {
  final NoteRepository noteRepo;

  NotesPlugin({required this.noteRepo});

  @override
  PluginManifest get manifest => const PluginManifest(
        id: 'notes',
        name: 'Notes',
        description: 'Creates notes and summarizes key points across workspace notes.',
        version: '1.0.0',
        author: 'Vysera',
        permissions: [
          PluginPermission.notesRead,
          PluginPermission.notesWrite,
        ],
        toolNames: ['CreateNoteTool', 'SummarizeNotesTool'],
      );

  @override
  List<HermesTool> get tools => [
        CreateNoteTool(noteRepo),
        SummarizeNotesTool(noteRepo),
      ];
}
