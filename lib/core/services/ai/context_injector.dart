import '../../domain/entities/space_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/entities/task_entity.dart';

class ContextInjector {
  /// Format workspace context into LLM system prompt prefix
  String injectWorkspaceContext({
    SpaceEntity? activeSpace,
    List<NoteEntity> recentNotes = const [],
    List<TaskEntity> pendingTasks = const [],
  }) {
    final buffer = StringBuffer();
    buffer.writeln('=== VYSERA LOCAL WORKSPACE CONTEXT ===');

    if (activeSpace != null) {
      buffer.writeln('Active Space: ${activeSpace.name} (${activeSpace.category.name})');
      if (activeSpace.description.isNotEmpty) {
        buffer.writeln('Space Description: ${activeSpace.description}');
      }
    } else {
      buffer.writeln('Active Space: None');
    }

    if (recentNotes.isNotEmpty) {
      buffer.writeln('\nRecent Notes (${recentNotes.length}):');
      for (final note in recentNotes.take(3)) {
        buffer.writeln('- ${note.title}');
      }
    }

    if (pendingTasks.isNotEmpty) {
      buffer.writeln('\nPending Tasks (${pendingTasks.length}):');
      for (final task in pendingTasks.take(5)) {
        buffer.writeln('- [${task.priority.name.toUpperCase()}] ${task.title}');
      }
    }

    buffer.writeln('=====================================\n');
    return buffer.toString();
  }
}
