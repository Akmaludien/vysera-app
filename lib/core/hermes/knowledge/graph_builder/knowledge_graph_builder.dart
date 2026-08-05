import '../../../domain/entities/activity_entity.dart';
import '../../../domain/entities/calendar_event_entity.dart';
import '../../../domain/entities/conversation_entity.dart';
import '../../../domain/entities/file_entity.dart';
import '../../../domain/entities/note_entity.dart';
import '../../../domain/entities/space_entity.dart';
import '../../../domain/entities/task_entity.dart';
import '../../../domain/repositories/activity_repository.dart';
import '../../../domain/repositories/calendar_repository.dart';
import '../../../domain/repositories/conversation_repository.dart';
import '../../../domain/repositories/file_repository.dart';
import '../../../domain/repositories/note_repository.dart';
import '../../../domain/repositories/space_repository.dart';
import '../../../domain/repositories/task_repository.dart';
import '../../memory/models/memory_entry.dart';
import '../../memory/models/memory_type.dart';
import '../../memory/stores/memory_store.dart';
import '../../plugins/plugin_registry.dart';
import '../../plugins/models/plugin_manifest.dart';
import '../models/knowledge_graph.dart';
import '../models/knowledge_node.dart';
import '../models/knowledge_node_type.dart';
import '../models/knowledge_relationship_type.dart';

/// Builds the in-memory [KnowledgeGraph] from existing Isar repositories.
///
/// The graph stores **no duplicate data**: every node is a lightweight
/// reference (`type:entityId`) to a real entity living in its repository.
///
/// The build runs in **two phases** so cross-source edges resolve regardless
/// of load order:
///   1. **Node phase** — add every node from all sources (spaces, tasks,
///      notes, files, calendar, conversations, activities, memory, plugins).
///   2. **Edge phase** — wire all structural relationships (contains/belongsTo,
///      dependsOn, references, createdFrom, occurredIn, executedBy).
class KnowledgeGraphBuilder {
  final SpaceRepository spaceRepo;
  final TaskRepository taskRepo;
  final NoteRepository noteRepo;
  final FileRepository fileRepo;
  final CalendarRepository calendarRepo;
  final ConversationRepository conversationRepo;
  final ActivityRepository activityRepo;
  final MemoryStore memoryStore;
  final PluginRegistry pluginRegistry;

  KnowledgeGraphBuilder({
    required this.spaceRepo,
    required this.taskRepo,
    required this.noteRepo,
    required this.fileRepo,
    required this.calendarRepo,
    required this.conversationRepo,
    required this.activityRepo,
    required this.memoryStore,
    required this.pluginRegistry,
  });

  /// Builds the full graph by loading all entities from repositories.
  Future<KnowledgeGraph> build() async {
    final graph = KnowledgeGraph();

    // Load all source data in parallel.
    final results = await Future.wait([
      spaceRepo.getSpaces(),
      taskRepo.getTasks(),
      noteRepo.getNotes(),
      fileRepo.getFiles(),
      calendarRepo.getEvents(),
      conversationRepo.getConversations(),
      activityRepo.getTimeline(),
      memoryStore.recent(limit: 200),
    ]);

    final spaces = results[0] as List<SpaceEntity>;
    final tasks = results[1] as List<TaskEntity>;
    final notes = results[2] as List<NoteEntity>;
    final files = results[3] as List<FileEntity>;
    final events = results[4] as List<CalendarEventEntity>;
    final conversations = results[5] as List<ConversationEntity>;
    final activities = results[6] as List<ActivityEntity>;
    final memories = results[7] as List<MemoryEntry>;

    // ── Phase 1: Nodes ────────────────────────────────────────────────
    for (final space in spaces) {
      graph.addNode(_spaceNode(space));
    }
    for (final task in tasks) {
      graph.addNode(_taskNode(task));
    }
    for (final note in notes) {
      graph.addNode(_noteNode(note));
    }
    for (final file in files) {
      graph.addNode(_fileNode(file));
    }
    for (final event in events) {
      graph.addNode(_eventNode(event));
    }
    for (final conversation in conversations) {
      graph.addNode(_conversationNode(conversation));
    }
    for (final activity in activities) {
      graph.addNode(_activityNode(activity));
    }
    for (final memory in memories) {
      graph.addNode(_memoryNode(memory));
    }
    for (final manifest in pluginRegistry.installedPlugins) {
      graph.addNode(_pluginNode(manifest));
    }

    // ── Phase 2: Edges ────────────────────────────────────────────────
    // Space containment + belongsTo.
    for (final space in spaces) {
      final spaceId = 'space:${space.id}';
      for (final node in graph.nodes) {
        if (node.spaceId == space.id && node.type != KnowledgeNodeType.space) {
          graph.addEdge(spaceId, node.id, KnowledgeRelationshipType.contains,
              context: 'space');
          graph.addEdge(node.id, spaceId, KnowledgeRelationshipType.belongsTo,
              context: 'space');
        }
      }
    }

    // Task → note dependency (structural).
    for (final task in tasks) {
      if (task.noteId == null) continue;
      final taskId = 'task:${task.id}';
      final noteId = 'note:${task.noteId}';
      if (graph.contains(noteId)) {
        graph.addEdge(taskId, noteId, KnowledgeRelationshipType.dependsOn,
            context: 'note');
      }
    }

    // Conversation → plugin (executed tool references).
    for (final conversation in conversations) {
      final conversationId = 'conversation:${conversation.id}';
      for (final message in conversation.messages) {
        if (message.executedTool == null) continue;
        final toolId = 'plugin:${message.executedTool!.toLowerCase()}';
        if (graph.contains(toolId)) {
          graph.addEdge(conversationId, toolId,
              KnowledgeRelationshipType.references,
              context: 'executedTool');
        }
      }
    }

    // Activity → space (occurredIn), activity → target (references),
    // activity → plugin (executedBy).
    for (final activity in activities) {
      final activityId = 'activity:${activity.id}';
      if (activity.spaceId != null) {
        final spaceId = 'space:${activity.spaceId}';
        if (graph.contains(spaceId)) {
          graph.addEdge(activityId, spaceId,
              KnowledgeRelationshipType.occurredIn,
              context: 'space');
        }
      }
      final target = _resolveActivityTarget(graph, activity);
      if (target != null) {
        graph.addEdge(activityId, target, KnowledgeRelationshipType.references,
            context: 'target');
      }
    }

    // Memory → conversation (createdFrom provenance).
    for (final memory in memories) {
      if (memory.type != MemoryType.conversation) continue;
      final memoryId = 'memory:${memory.id}';
      final title = memory.title.toLowerCase();
      for (final conv in graph.nodesOfType(KnowledgeNodeType.conversation)) {
        final convLabel = conv.label.toLowerCase();
        if (title.contains(convLabel) || convLabel.contains(title)) {
          graph.addEdge(memoryId, conv.id,
              KnowledgeRelationshipType.createdFrom,
              provenance: 'inferred',
              context: 'conversation');
        }
      }
    }

    // Plugin → activity (executedBy, best-effort label match).
    for (final manifest in pluginRegistry.installedPlugins) {
      final pluginId = 'plugin:${manifest.id}';
      for (final toolName in manifest.toolNames) {
        final toolLower = toolName.toLowerCase();
        for (final activity in activities) {
          final matches = activity.type == ActivityType.aiAction ||
              activity.description.toLowerCase().contains(toolLower) ||
              activity.title.toLowerCase().contains(toolLower);
          if (!matches) continue;
          final activityId = 'activity:${activity.id}';
          if (graph.contains(activityId)) {
            graph.addEdge(activityId, pluginId,
                KnowledgeRelationshipType.executedBy,
                context: toolName,
                provenance: 'inferred');
          }
        }
      }
    }

    return graph;
  }

  // ── Node factories ──────────────────────────────────────────────────

  KnowledgeNode _spaceNode(SpaceEntity space) => KnowledgeNode(
        id: 'space:${space.id}',
        type: KnowledgeNodeType.space,
        entityId: space.id,
        label: space.name,
        summary: space.description,
        tags: [space.category.name],
        spaceId: space.id,
        updatedAt: space.updatedAt,
        attributes: {
          'icon': space.icon,
          'color': space.color,
          'isFeatured': space.isFeatured,
        },
      );

  KnowledgeNode _taskNode(TaskEntity task) => KnowledgeNode(
        id: 'task:${task.id}',
        type: KnowledgeNodeType.task,
        entityId: task.id,
        label: task.title,
        summary: task.description,
        tags: task.labels,
        spaceId: task.spaceId,
        updatedAt: task.updatedAt,
        attributes: {
          'priority': task.priority.name,
          'status': task.status.name,
          'dueDate': task.dueDate,
        },
      );

  KnowledgeNode _noteNode(NoteEntity note) => KnowledgeNode(
        id: 'note:${note.id}',
        type: KnowledgeNodeType.note,
        entityId: note.id,
        label: note.title,
        summary: _truncate(note.content, 200),
        tags: note.tags,
        spaceId: note.spaceId,
        updatedAt: note.updatedAt,
        attributes: {'isPinned': note.isPinned},
      );

  KnowledgeNode _fileNode(FileEntity file) => KnowledgeNode(
        id: 'file:${file.id}',
        type: KnowledgeNodeType.file,
        entityId: file.id,
        label: file.name,
        summary: file.mimeType,
        tags: file.tags,
        spaceId: file.spaceId,
        updatedAt: file.updatedAt,
        attributes: {
          'sizeBytes': file.sizeBytes,
          'extension': file.extension,
        },
      );

  KnowledgeNode _eventNode(CalendarEventEntity event) => KnowledgeNode(
        id: 'calendar:${event.id}',
        type: KnowledgeNodeType.calendar,
        entityId: event.id,
        label: event.title,
        summary: event.description,
        tags: const ['calendar', 'event'],
        spaceId: event.spaceId,
        updatedAt: event.updatedAt,
        attributes: {
          'startTime': event.startTime.toIso8601String(),
          'endTime': event.endTime.toIso8601String(),
          'location': event.location,
        },
      );

  KnowledgeNode _conversationNode(ConversationEntity conversation) =>
      KnowledgeNode(
        id: 'conversation:${conversation.id}',
        type: KnowledgeNodeType.conversation,
        entityId: conversation.id,
        label: conversation.title,
        summary: '${conversation.messages.length} messages',
        tags: const ['conversation'],
        spaceId: conversation.spaceId,
        updatedAt: conversation.updatedAt,
        attributes: {
          'messageCount': conversation.messages.length,
        },
      );

  KnowledgeNode _activityNode(ActivityEntity activity) => KnowledgeNode(
        id: 'activity:${activity.id}',
        type: KnowledgeNodeType.activity,
        entityId: activity.id,
        label: activity.title,
        summary: activity.description,
        tags: const ['activity'],
        spaceId: activity.spaceId,
        updatedAt: activity.updatedAt,
        attributes: {
          'type': activity.type.name,
          'targetType': activity.targetType.name,
          'timestamp': activity.timestamp.toIso8601String(),
        },
      );

  KnowledgeNode _memoryNode(MemoryEntry memory) => KnowledgeNode(
        id: 'memory:${memory.id}',
        type: KnowledgeNodeType.memory,
        entityId: memory.id,
        label: memory.title,
        summary: _truncate(memory.content, 200),
        tags: memory.tags,
        updatedAt: memory.updatedAt,
        source: memory.source,
        attributes: {
          'memoryType': memory.type.name,
          'importance': memory.importanceScore,
          'accessCount': memory.accessCount,
        },
      );

  KnowledgeNode _pluginNode(PluginManifest manifest) => KnowledgeNode(
        id: 'plugin:${manifest.id}',
        type: KnowledgeNodeType.plugin,
        entityId: manifest.id,
        label: manifest.name,
        summary: manifest.description,
        tags: manifest.toolNames,
        updatedAt: DateTime.now(),
        attributes: {
          'version': manifest.version,
          'author': manifest.author,
          'enabled': manifest.enabled,
        },
      );

  // ── Helpers ─────────────────────────────────────────────────────────

  String? _resolveActivityTarget(
    KnowledgeGraph graph,
    ActivityEntity activity,
  ) {
    final nodeType = switch (activity.targetType.name) {
      'space' => KnowledgeNodeType.space,
      'task' => KnowledgeNodeType.task,
      'note' => KnowledgeNodeType.note,
      'file' => KnowledgeNodeType.file,
      'calendar' => KnowledgeNodeType.calendar,
      'ai' => KnowledgeNodeType.plugin,
      _ => null,
    };
    if (nodeType == null) return null;

    final haystack = '${activity.title} ${activity.description}'.toLowerCase();
    KnowledgeNode? best;
    var bestScore = 0.0;
    for (final node in graph.nodesOfType(nodeType)) {
      if (activity.spaceId != null &&
          node.spaceId != null &&
          node.spaceId != activity.spaceId) {
        continue;
      }
      final label = node.label.toLowerCase();
      if (label.isEmpty) continue;
      if (haystack.contains(label)) {
        final score = label.length.toDouble() / haystack.length;
        if (score > bestScore) {
          bestScore = score;
          best = node;
        }
      }
    }
    return best?.id;
  }

  String _truncate(String value, int max) =>
      value.length <= max ? value : '${value.substring(0, max)}…';
}
