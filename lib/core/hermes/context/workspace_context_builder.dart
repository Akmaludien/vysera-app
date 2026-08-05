import '../../domain/repositories/space_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/repositories/file_repository.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../../domain/repositories/activity_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../../domain/entities/space_entity.dart';
import '../models/hermes_context.dart';

class WorkspaceContextBuilder {
  final SpaceRepository spaceRepo;
  final TaskRepository taskRepo;
  final NoteRepository noteRepo;
  final FileRepository fileRepo;
  final CalendarRepository calendarRepo;
  final ActivityRepository activityRepo;
  final ProfileRepository profileRepo;
  final ConversationRepository conversationRepo;

  WorkspaceContextBuilder({
    required this.spaceRepo,
    required this.taskRepo,
    required this.noteRepo,
    required this.fileRepo,
    required this.calendarRepo,
    required this.activityRepo,
    required this.profileRepo,
    required this.conversationRepo,
  });

  Future<HermesContext> buildContext({SpaceEntity? activeSpace, String? conversationId}) async {
    final spaceId = activeSpace?.id;

    final tasksFuture = taskRepo.getTasks(spaceId: spaceId);
    final notesFuture = noteRepo.getNotes(spaceId: spaceId);
    final filesFuture = fileRepo.getFiles(spaceId: spaceId);
    final eventsFuture = calendarRepo.getEvents(spaceId: spaceId);
    final activitiesFuture = activityRepo.getTimeline(spaceId: spaceId);
    final summaryFuture = profileRepo.getProfileSummary();
    final conversationFuture = conversationId != null ? conversationRepo.getConversationById(conversationId) : Future.value(null);

    final results = await Future.wait([
      tasksFuture,
      notesFuture,
      filesFuture,
      eventsFuture,
      activitiesFuture,
      summaryFuture,
      conversationFuture,
    ]);

    return HermesContext(
      activeSpace: activeSpace,
      activeTasks: results[0] as List<dynamic> != [] ? (results[0] as List).cast() : [],
      recentNotes: results[1] as List<dynamic> != [] ? (results[1] as List).cast() : [],
      recentFiles: results[2] as List<dynamic> != [] ? (results[2] as List).cast() : [],
      upcomingEvents: results[3] as List<dynamic> != [] ? (results[3] as List).cast() : [],
      recentActivities: results[4] as List<dynamic> != [] ? (results[4] as List).cast() : [],
      productivitySummary: results[5] as Map<String, dynamic>,
      conversationHistory: results[6] != null ? (results[6] as dynamic).messages : [],
    );
  }
}
