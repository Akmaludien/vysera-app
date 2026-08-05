import 'base_entity.dart';

class CalendarEventEntity extends BaseEntity {
  final String title;
  final String description;
  final String? spaceId;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAllDay;
  final String location;

  const CalendarEventEntity({
    required super.id,
    required this.title,
    this.description = '',
    this.spaceId,
    required this.startTime,
    required this.endTime,
    this.isAllDay = false,
    this.location = '',
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'spaceId': spaceId,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'isAllDay': isAllDay,
    'location': location,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory CalendarEventEntity.fromJson(Map<String, dynamic> json) => CalendarEventEntity(
    id: json['id'] as String,
    title: json['title'] as String? ?? 'Untitled Event',
    description: json['description'] as String? ?? '',
    spaceId: json['spaceId'] as String?,
    startTime: DateTime.parse(json['startTime'] as String? ?? DateTime.now().toIso8601String()),
    endTime: DateTime.parse(json['endTime'] as String? ?? DateTime.now().toIso8601String()),
    isAllDay: json['isAllDay'] as bool? ?? false,
    location: json['location'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
    updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
  );
}
