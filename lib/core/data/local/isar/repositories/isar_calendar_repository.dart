import 'package:isar/isar.dart';
import '../../../../domain/entities/calendar_event_entity.dart';
import '../../../../domain/repositories/calendar_repository.dart';
import '../models/calendar_model.dart';
import '../fast_hash.dart';

class IsarCalendarRepository implements CalendarRepository {
  final Isar isar;

  IsarCalendarRepository(this.isar);

  @override
  Future<List<CalendarEventEntity>> getEvents({String? spaceId}) async {
    final models = await isar.calendarModels.where().findAll();
    if (models.isEmpty) {
      final defaultEvent = CalendarEventEntity(
        id: 'event_1',
        title: 'Q4 Product Alignment Sync',
        description: 'Review Clean Architecture Flutter port progress.',
        spaceId: 'spc_q4_strategy',
        startTime: DateTime.now().add(const Duration(hours: 2)),
        endTime: DateTime.now().add(const Duration(hours: 3)),
        location: 'Google Meet',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        updatedAt: DateTime.now(),
      );
      await createEvent(defaultEvent);
      return [defaultEvent];
    }
    final events = models.map((m) => m.toEntity()).toList();
    if (spaceId == null) return events;
    return events.where((e) => e.spaceId == spaceId).toList();
  }

  @override
  Future<CalendarEventEntity?> getEventById(String id) async {
    final model = await isar.calendarModels.get(fastHash(id));
    return model?.toEntity();
  }

  @override
  Future<CalendarEventEntity> createEvent(CalendarEventEntity event) async {
    final model = CalendarModel.fromEntity(event);
    await isar.writeTxn(() async {
      await isar.calendarModels.put(model);
    });
    return event;
  }

  @override
  Future<CalendarEventEntity> updateEvent(CalendarEventEntity event) async {
    final model = CalendarModel.fromEntity(event);
    await isar.writeTxn(() async {
      await isar.calendarModels.put(model);
    });
    return event;
  }

  @override
  Future<void> deleteEvent(String id) async {
    await isar.writeTxn(() async {
      await isar.calendarModels.delete(fastHash(id));
    });
  }
}
