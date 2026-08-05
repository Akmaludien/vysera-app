import '../../../domain/repositories/calendar_repository.dart';
import '../../tools/hermes_tool_interface.dart';
import '../../tools/create_calendar_event_tool.dart';
import '../hermes_plugin.dart';
import '../models/plugin_manifest.dart';
import '../models/plugin_permission.dart';

/// Builtin Calendar plugin.
///
/// Exposes [CreateCalendarEventTool] which schedules calendar events with a
/// title and time range.
class CalendarPlugin extends HermesPlugin {
  final CalendarRepository calendarRepo;

  CalendarPlugin({required this.calendarRepo});

  @override
  PluginManifest get manifest => const PluginManifest(
        id: 'calendar',
        name: 'Calendar',
        description: 'Schedules and manages calendar events in the workspace.',
        version: '1.0.0',
        author: 'Vysera',
        permissions: [
          PluginPermission.calendarRead,
          PluginPermission.calendarWrite,
        ],
        toolNames: ['CreateCalendarEventTool'],
      );

  @override
  List<HermesTool> get tools => [CreateCalendarEventTool(calendarRepo)];
}
