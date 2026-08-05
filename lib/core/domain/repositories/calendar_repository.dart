import '../entities/calendar_event_entity.dart';

abstract class CalendarRepository {
  Future<List<CalendarEventEntity>> getEvents({String? spaceId});
  Future<CalendarEventEntity?> getEventById(String id);
  Future<CalendarEventEntity> createEvent(CalendarEventEntity event);
  Future<CalendarEventEntity> updateEvent(CalendarEventEntity event);
  Future<void> deleteEvent(String id);
}
