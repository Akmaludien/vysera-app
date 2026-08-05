import '../../domain/repositories/calendar_repository.dart';
import '../../domain/entities/calendar_event_entity.dart';
import 'hermes_tool_interface.dart';

class CreateCalendarEventTool implements HermesTool {
  final CalendarRepository calendarRepo;

  CreateCalendarEventTool(this.calendarRepo);

  @override
  String get name => 'CreateCalendarEventTool';

  @override
  String get description => 'Schedules a calendar event with specified title and time range.';

  @override
  Map<String, dynamic> get parameters => {
        'title': 'String (Event title)',
        'location': 'String? (Optional meeting location)',
        'durationMinutes': 'int? (Duration in minutes, default 60)',
      };

  @override
  Future<dynamic> execute(Map<String, dynamic> args) async {
    final title = args['title'] as String? ?? 'Scheduled Event';
    final location = args['location'] as String? ?? 'Online Meeting';
    final durationMinutes = args['durationMinutes'] as int? ?? 60;

    final startTime = DateTime.now().add(const Duration(hours: 1));
    final endTime = startTime.add(Duration(minutes: durationMinutes));

    final event = CalendarEventEntity(
      id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      startTime: startTime,
      endTime: endTime,
      location: location,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final created = await calendarRepo.createEvent(event);
    return {'status': 'success', 'eventId': created.id, 'title': created.title};
  }
}
