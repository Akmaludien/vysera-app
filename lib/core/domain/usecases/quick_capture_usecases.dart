import '../../../shared/result.dart';
import '../entities/note_entity.dart';
import '../entities/task_entity.dart';
import '../entities/calendar_event_entity.dart';
import '../repositories/note_repository.dart';
import '../repositories/task_repository.dart';
import '../repositories/calendar_repository.dart';

class QuickCaptureNoteUseCase {
  final NoteRepository repository;
  QuickCaptureNoteUseCase(this.repository);

  Future<Result<NoteEntity, Exception>> execute({
    required String title,
    required String content,
    String? spaceId,
    List<String> tags = const [],
  }) async {
    try {
      final note = NoteEntity(
        id: 'note_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        content: content,
        spaceId: spaceId,
        tags: tags,
        isPinned: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await repository.createNote(note);
      return Result.success(created);
    } catch (e) {
      return Result.failure(Exception('Quick capture note failed: $e'));
    }
  }
}

class QuickCaptureTaskUseCase {
  final TaskRepository repository;
  QuickCaptureTaskUseCase(this.repository);

  Future<Result<TaskEntity, Exception>> execute({
    required String title,
    required String description,
    String? spaceId,
    TaskPriority priority = TaskPriority.medium,
    String? dueDate,
  }) async {
    try {
      final task = TaskEntity(
        id: 'task_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description,
        spaceId: spaceId,
        priority: priority,
        status: TaskStatus.todo,
        dueDate: dueDate ?? 'Today',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await repository.createTask(task);
      return Result.success(created);
    } catch (e) {
      return Result.failure(Exception('Quick capture task failed: $e'));
    }
  }
}

class QuickCaptureCalendarEventUseCase {
  final CalendarRepository repository;
  QuickCaptureCalendarEventUseCase(this.repository);

  Future<Result<CalendarEventEntity, Exception>> execute({
    required String title,
    required String description,
    String? spaceId,
    required DateTime startTime,
    required DateTime endTime,
    String location = 'Google Meet',
  }) async {
    try {
      final event = CalendarEventEntity(
        id: 'event_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description,
        spaceId: spaceId,
        startTime: startTime,
        endTime: endTime,
        location: location,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await repository.createEvent(event);
      return Result.success(created);
    } catch (e) {
      return Result.failure(Exception('Quick capture calendar event failed: $e'));
    }
  }
}
