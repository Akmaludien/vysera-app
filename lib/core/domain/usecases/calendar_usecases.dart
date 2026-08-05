import '../../../shared/result.dart';
import '../entities/calendar_event_entity.dart';
import '../repositories/calendar_repository.dart';

class GetCalendarTimelineUseCase {
  final CalendarRepository repository;
  GetCalendarTimelineUseCase(this.repository);

  Future<Result<List<CalendarEventEntity>, Exception>> execute({String? spaceId}) async {
    try {
      final events = await repository.getEvents(spaceId: spaceId);
      return Result.success(events);
    } catch (e) {
      return Result.failure(Exception('Failed to get calendar timeline: $e'));
    }
  }
}

class CreateCalendarEventUseCase {
  final CalendarRepository repository;
  CreateCalendarEventUseCase(this.repository);

  Future<Result<CalendarEventEntity, Exception>> execute(CalendarEventEntity event) async {
    try {
      final created = await repository.createEvent(event);
      return Result.success(created);
    } catch (e) {
      return Result.failure(Exception('Failed to create calendar event: $e'));
    }
  }
}

class UpdateCalendarEventUseCase {
  final CalendarRepository repository;
  UpdateCalendarEventUseCase(this.repository);

  Future<Result<CalendarEventEntity, Exception>> execute(CalendarEventEntity event) async {
    try {
      final updated = await repository.updateEvent(event);
      return Result.success(updated);
    } catch (e) {
      return Result.failure(Exception('Failed to update calendar event: $e'));
    }
  }
}

class DeleteCalendarEventUseCase {
  final CalendarRepository repository;
  DeleteCalendarEventUseCase(this.repository);

  Future<Result<void, Exception>> execute(String id) async {
    try {
      await repository.deleteEvent(id);
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to delete calendar event: $e'));
    }
  }
}
