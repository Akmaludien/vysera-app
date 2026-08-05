import 'package:isar/isar.dart';
import '../../../../domain/entities/calendar_event_entity.dart';
import '../fast_hash.dart';

part 'calendar_model.g.dart';

@collection
class CalendarModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String title;
  final String description;
  final String? spaceId;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAllDay;
  final String location;
  final DateTime createdAt;
  final DateTime updatedAt;

  CalendarModel({
    required this.id,
    required this.title,
    this.description = '',
    this.spaceId,
    required this.startTime,
    required this.endTime,
    this.isAllDay = false,
    this.location = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory CalendarModel.fromEntity(CalendarEventEntity entity) {
    return CalendarModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      spaceId: entity.spaceId,
      startTime: entity.startTime,
      endTime: entity.endTime,
      isAllDay: entity.isAllDay,
      location: entity.location,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  CalendarEventEntity toEntity() {
    return CalendarEventEntity(
      id: id,
      title: title,
      description: description,
      spaceId: spaceId,
      startTime: startTime,
      endTime: endTime,
      isAllDay: isAllDay,
      location: location,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
