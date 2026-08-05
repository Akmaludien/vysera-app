import '../../../domain/repositories/space_repository.dart';
import '../../../domain/repositories/task_repository.dart';
import '../../../domain/repositories/note_repository.dart';
import '../../../domain/repositories/file_repository.dart';
import '../../../domain/repositories/calendar_repository.dart';
import '../../../domain/repositories/activity_repository.dart';
import '../../../domain/repositories/profile_repository.dart';
import '../../../domain/repositories/conversation_repository.dart';
import '../../tools/hermes_tool_interface.dart';
import '../../tools/workspace_context_tool.dart';
import '../hermes_plugin.dart';
import '../models/plugin_manifest.dart';
import '../models/plugin_permission.dart';

/// Builtin Workspace plugin.
///
/// Exposes the [WorkspaceContextTool] (read-only workspace snapshot). The
/// Search, Task, Notes, Calendar and Analytics plugins each register their own
/// tools; this plugin centralizes workspace-level context gathering.
class WorkspacePlugin extends HermesPlugin {
  final SpaceRepository spaceRepo;
  final TaskRepository taskRepo;
  final NoteRepository noteRepo;
  final FileRepository fileRepo;
  final CalendarRepository calendarRepo;
  final ActivityRepository activityRepo;
  final ProfileRepository profileRepo;
  final ConversationRepository conversationRepo;

  WorkspacePlugin({
    required this.spaceRepo,
    required this.taskRepo,
    required this.noteRepo,
    required this.fileRepo,
    required this.calendarRepo,
    required this.activityRepo,
    required this.profileRepo,
    required this.conversationRepo,
  });

  @override
  PluginManifest get manifest => const PluginManifest(
        id: 'workspace',
        name: 'Workspace',
        description: 'Reads structured workspace context (space, tasks, notes, files, calendar, activity, productivity).',
        version: '1.0.0',
        author: 'Vysera',
        permissions: [PluginPermission.workspaceRead],
        toolNames: ['WorkspaceContextTool'],
      );

  @override
  List<HermesTool> get tools => [
        WorkspaceContextTool(
          spaceRepo: spaceRepo,
          taskRepo: taskRepo,
          noteRepo: noteRepo,
          fileRepo: fileRepo,
          calendarRepo: calendarRepo,
          activityRepo: activityRepo,
          profileRepo: profileRepo,
          conversationRepo: conversationRepo,
        ),
      ];
}
