import '../../../../domain/entities/search_result_entity.dart';
import '../../../../domain/repositories/search_repository.dart';
import '../../../../domain/repositories/space_repository.dart';
import '../../../../domain/repositories/task_repository.dart';
import '../../../../domain/repositories/note_repository.dart';
import '../../../../domain/repositories/file_repository.dart';
import '../../../../domain/repositories/calendar_repository.dart';

class IsarSearchRepository implements SearchRepository {
  final SpaceRepository spaceRepo;
  final TaskRepository taskRepo;
  final NoteRepository noteRepo;
  final FileRepository fileRepo;
  final CalendarRepository calendarRepo;

  IsarSearchRepository({
    required this.spaceRepo,
    required this.taskRepo,
    required this.noteRepo,
    required this.fileRepo,
    required this.calendarRepo,
  });

  @override
  Future<List<SearchResultEntity>> search({
    required String query,
    String? spaceId,
    SearchResultType? typeFilter,
  }) async {
    final results = <SearchResultEntity>[];
    final q = query.trim().toLowerCase();

    if (typeFilter == null || typeFilter == SearchResultType.space) {
      final spaces = await spaceRepo.getSpaces();
      for (final s in spaces) {
        if (q.isEmpty || s.name.toLowerCase().contains(q) || s.description.toLowerCase().contains(q)) {
          results.add(SearchResultEntity(
            id: s.id,
            title: s.name,
            snippet: s.description,
            type: SearchResultType.space,
            spaceId: s.id,
            spaceName: s.name,
            routeUrl: '/spaces',
            score: 0.95,
          ));
        }
      }
    }

    if (typeFilter == null || typeFilter == SearchResultType.task) {
      final tasks = await taskRepo.getTasks(spaceId: spaceId);
      for (final t in tasks) {
        if (q.isEmpty || t.title.toLowerCase().contains(q) || t.description.toLowerCase().contains(q)) {
          results.add(SearchResultEntity(
            id: t.id,
            title: t.title,
            snippet: t.description.isEmpty ? 'Task priority: ${t.priority.name}' : t.description,
            type: SearchResultType.task,
            spaceId: t.spaceId,
            spaceName: t.spaceId ?? 'Global',
            routeUrl: '/tasks',
            score: 0.90,
          ));
        }
      }
    }

    if (typeFilter == null || typeFilter == SearchResultType.note) {
      final notes = await noteRepo.getNotes(spaceId: spaceId);
      for (final n in notes) {
        if (q.isEmpty || n.title.toLowerCase().contains(q) || n.content.toLowerCase().contains(q)) {
          results.add(SearchResultEntity(
            id: n.id,
            title: n.title,
            snippet: n.content.isEmpty ? 'Knowledge Note' : n.content,
            type: SearchResultType.note,
            spaceId: n.spaceId,
            spaceName: n.spaceId ?? 'Global',
            routeUrl: '/notes',
            score: 0.88,
          ));
        }
      }
    }

    if (typeFilter == null || typeFilter == SearchResultType.file) {
      final files = await fileRepo.getFiles(spaceId: spaceId);
      for (final f in files) {
        if (q.isEmpty || f.name.toLowerCase().contains(q) || f.tags.any((t) => t.toLowerCase().contains(q))) {
          results.add(SearchResultEntity(
            id: f.id,
            title: f.name,
            snippet: 'Asset extension: ${f.extension.toUpperCase()}',
            type: SearchResultType.file,
            spaceId: f.spaceId,
            spaceName: f.spaceId ?? 'Global',
            routeUrl: '/files',
            score: 0.85,
          ));
        }
      }
    }

    if (typeFilter == null || typeFilter == SearchResultType.calendar) {
      final events = await calendarRepo.getEvents(spaceId: spaceId);
      for (final e in events) {
        if (q.isEmpty || e.title.toLowerCase().contains(q) || e.location.toLowerCase().contains(q)) {
          results.add(SearchResultEntity(
            id: e.id,
            title: e.title,
            snippet: 'Calendar event at ${e.location}',
            type: SearchResultType.calendar,
            spaceId: e.spaceId,
            spaceName: e.spaceId ?? 'Global',
            routeUrl: '/calendar',
            score: 0.82,
          ));
        }
      }
    }

    return results;
  }
}
