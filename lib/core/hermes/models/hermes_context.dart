import '../../domain/entities/space_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/entities/file_entity.dart';
import '../../domain/entities/calendar_event_entity.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/entities/conversation_entity.dart';

class HermesContext {
  final SpaceEntity? activeSpace;
  final List<TaskEntity> activeTasks;
  final List<NoteEntity> recentNotes;
  final List<FileEntity> recentFiles;
  final List<CalendarEventEntity> upcomingEvents;
  final List<ActivityEntity> recentActivities;
  final Map<String, dynamic> productivitySummary;
  final List<ChatMessageEntity> conversationHistory;

  const HermesContext({
    this.activeSpace,
    this.activeTasks = const [],
    this.recentNotes = const [],
    this.recentFiles = const [],
    this.upcomingEvents = const [],
    this.recentActivities = const [],
    this.productivitySummary = const {},
    this.conversationHistory = const [],
  });

  String toPromptContext() {
    final buffer = StringBuffer();

    buffer.writeln('=== HERMES WORKSPACE CONTEXT ===');
    if (activeSpace != null) {
      buffer.writeln('• Active Space: ${activeSpace!.icon} ${activeSpace!.name} (${activeSpace!.description})');
    } else {
      buffer.writeln('• Active Space: General Workspace');
    }

    if (activeTasks.isNotEmpty) {
      buffer.writeln('\n--- Active Tasks (${activeTasks.length}) ---');
      for (final t in activeTasks.take(5)) {
        buffer.writeln('  [${t.status.name}] ${t.title} (Priority: ${t.priority.name}, Due: ${t.dueDate ?? 'None'})');
      }
    }

    if (recentNotes.isNotEmpty) {
      buffer.writeln('\n--- Recent Notes (${recentNotes.length}) ---');
      for (final n in recentNotes.take(5)) {
        buffer.writeln('  • ${n.title} (Tags: ${n.tags.join(', ')}, Updated: ${n.updatedAt.toIso8601String()})');
      }
    }

    if (upcomingEvents.isNotEmpty) {
      buffer.writeln('\n--- Upcoming Calendar Events (${upcomingEvents.length}) ---');
      for (final e in upcomingEvents.take(5)) {
        buffer.writeln('  📅 ${e.title} at ${e.startTime.toIso8601String()} (${e.location})');
      }
    }

    if (productivitySummary.isNotEmpty) {
      buffer.writeln('\n--- Productivity Summary ---');
      buffer.writeln('  Score: ${productivitySummary['productivityScore'] ?? 85}/100 | Active Tasks: ${productivitySummary['activeTasks'] ?? 0}');
    }

    buffer.writeln('================================');
    return buffer.toString();
  }
}
