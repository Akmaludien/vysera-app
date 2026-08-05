import '../../domain/repositories/space_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/repositories/file_repository.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../../domain/repositories/activity_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../../domain/entities/space_entity.dart';
import '../context/workspace_context_builder.dart';
import '../models/hermes_context.dart';
import '../tools/hermes_tool_interface.dart';

/// HermesTool exposed by the Workspace plugin.
///
/// Returns a structured snapshot of the active workspace (space, tasks,
/// notes, files, calendar events, activity timeline and productivity
/// summary) so the planner/executor can feed context to the LLM pipeline.
class WorkspaceContextTool implements HermesTool {
  final WorkspaceContextBuilder contextBuilder;

  WorkspaceContextTool({
    required SpaceRepository spaceRepo,
    required TaskRepository taskRepo,
    required NoteRepository noteRepo,
    required FileRepository fileRepo,
    required CalendarRepository calendarRepo,
    required ActivityRepository activityRepo,
    required ProfileRepository profileRepo,
    required ConversationRepository conversationRepo,
  }) : contextBuilder = WorkspaceContextBuilder(
          spaceRepo: spaceRepo,
          taskRepo: taskRepo,
          noteRepo: noteRepo,
          fileRepo: fileRepo,
          calendarRepo: calendarRepo,
          activityRepo: activityRepo,
          profileRepo: profileRepo,
          conversationRepo: conversationRepo,
        );

  @override
  String get name => 'WorkspaceContextTool';

  @override
  String get description => 'Builds a structured snapshot of the active workspace (space, tasks, notes, files, calendar, activity, productivity).';

  @override
  Map<String, dynamic> get parameters => {
        'spaceId': 'String? (Optional space id)',
        'conversationId': 'String? (Optional conversation id)',
      };

  @override
  Future<dynamic> execute(Map<String, dynamic> args) async {
    final spaceId = args['spaceId'] as String?;
    final conversationId = args['conversationId'] as String?;

    final HermesContext context;
    if (spaceId != null) {
      // Build with a lightweight space entity carrying the id so repository
      // queries are scoped correctly.
      final placeholder = SpaceEntity(
        id: spaceId,
        name: 'Space',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      context = await contextBuilder.buildContext(
        activeSpace: placeholder,
        conversationId: conversationId,
      );
    } else {
      context = await contextBuilder.buildContext(conversationId: conversationId);
    }

    return {
      'status': 'success',
      'activeSpace': context.activeSpace?.toJson(),
      'activeTasks': context.activeTasks.map((t) => t.toJson()).toList(),
      'recentNotes': context.recentNotes.map((n) => n.toJson()).toList(),
      'recentFiles': context.recentFiles.map((f) => f.toJson()).toList(),
      'upcomingEvents': context.upcomingEvents.map((e) => e.toJson()).toList(),
      'recentActivities': context.recentActivities.map((a) => a.toJson()).toList(),
      'productivitySummary': context.productivitySummary,
      'conversationHistory': context.conversationHistory.map((c) => c.toJson()).toList(),
      'promptContext': context.toPromptContext(),
    };
  }
}
