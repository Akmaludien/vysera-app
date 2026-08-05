import '../../../domain/repositories/space_repository.dart';
import '../../../domain/repositories/task_repository.dart';
import '../../../domain/repositories/note_repository.dart';
import '../../../domain/repositories/file_repository.dart';
import '../../../domain/repositories/calendar_repository.dart';
import '../../../domain/repositories/activity_repository.dart';
import '../../../domain/repositories/profile_repository.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../models/memory_entry.dart';
import '../models/memory_type.dart';
import '../stores/memory_store.dart';

class WorkspaceSnapshotService {
  final MemoryStore memoryStore;
  final SpaceRepository spaceRepo;
  final TaskRepository taskRepo;
  final NoteRepository noteRepo;
  final FileRepository fileRepo;
  final CalendarRepository calendarRepo;
  final ActivityRepository activityRepo;
  final ProfileRepository profileRepo;
  final SettingsRepository settingsRepo;

  WorkspaceSnapshotService({
    required this.memoryStore,
    required this.spaceRepo,
    required this.taskRepo,
    required this.noteRepo,
    required this.fileRepo,
    required this.calendarRepo,
    required this.activityRepo,
    required this.profileRepo,
    required this.settingsRepo,
  });

  Future<MemoryEntry> createSnapshot({String? spaceId}) async {
    final spaces = await spaceRepo.getSpaces();
    final tasks = await taskRepo.getTasks(spaceId: spaceId);
    final notes = await noteRepo.getNotes(spaceId: spaceId);
    final files = await fileRepo.getFiles(spaceId: spaceId);
    final events = await calendarRepo.getEvents(spaceId: spaceId);
    final activities = await activityRepo.getTimeline(spaceId: spaceId);
    final settings = await settingsRepo.getSettings();
    final profile = await profileRepo.getProfile();

    final snapshotBuffer = StringBuffer();
    snapshotBuffer.writeln('=== WORKSPACE SNAPSHOT (${DateTime.now().toIso8601String()}) ===');
    snapshotBuffer.writeln('Spaces (${spaces.length}): ${spaces.map((s) => s.name).join(', ')}');
    snapshotBuffer.writeln('Tasks (${tasks.length}): ${tasks.take(5).map((t) => t.title).join(', ')}');
    snapshotBuffer.writeln('Notes (${notes.length}): ${notes.take(5).map((n) => n.title).join(', ')}');
    snapshotBuffer.writeln('Files (${files.length}): ${files.take(5).map((f) => f.name).join(', ')}');
    snapshotBuffer.writeln('Calendar Events (${events.length})');
    snapshotBuffer.writeln('Activities (${activities.length})');
    snapshotBuffer.writeln('Settings: Theme=${settings.theme}, Lang=${settings.language}');
    snapshotBuffer.writeln('Profile: ${profile.name} (${profile.email})');

    final entry = MemoryEntry(
      id: 'snapshot_${DateTime.now().millisecondsSinceEpoch}',
      type: MemoryType.workspace,
      title: 'Workspace Snapshot (${DateTime.now().toIso8601String().substring(0, 10)})',
      content: snapshotBuffer.toString(),
      summary: 'Snapshot of ${spaces.length} spaces, ${tasks.length} tasks, ${notes.length} notes',
      tags: ['workspace', 'snapshot'],
      source: 'WorkspaceSnapshotService',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      importanceScore: 0.9,
      lastAccessed: DateTime.now(),
      metadata: {'spaceId': spaceId},
    );

    await memoryStore.save(entry);
    return entry;
  }
}
