import '../../memory/models/memory_entry.dart';
import '../../memory/models/memory_type.dart';
import '../../memory/stores/memory_store.dart';
import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/shared_context.dart';
import 'hermes_agent.dart';

/// Memory agent — persists, retrieves, and manages memories / shared context.
///
/// Uses the existing [MemoryStore] to save interaction memories, retrieve
/// relevant memories, and surface important ones.
class MemoryAgent extends HermesAgent {
  final MemoryStore memoryStore;

  MemoryAgent({required this.memoryStore})
      : super(AgentDescriptor(
          id: 'memory',
          name: 'Memory Agent',
          role: AgentRole.memory,
          description: 'Persists, retrieves, and manages memories.',
          capabilities: const ['memory', 'persistence', 'recall'],
        ));

  @override
  Future<AgentResponse> process(
    AgentTask task, {
    SharedContext? context,
  }) {
    return guardBusy(() async {
      final action = task.input['action'] as String? ?? 'save';

      switch (action) {
        case 'save':
          final title = task.input['title'] as String? ?? task.objective;
          final content = task.input['content'] as String? ?? '';
          final tags = (task.input['tags'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList();
          final entry = MemoryEntry(
            id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
            type: MemoryType.fact,
            title: title,
            content: content,
            tags: tags,
            source: 'multi_agent:memory',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            importanceScore: (task.input['importance'] as num?)?.toDouble() ?? 0.6,
            lastAccessed: DateTime.now(),
          );
          await memoryStore.save(entry);
          context?.record('memory agent saved "${entry.title}"');
          return AgentResponse(
            agentId: id,
            role: role,
            success: true,
            data: {'saved': entry.id},
            confidence: 0.95,
            correlationId: task.correlationId,
          );

        case 'retrieve':
          final query = task.input['query'] as String? ?? '';
          final memories = await memoryStore.search(query: query, limit: 5);
          context?.set('retrieved_memories_${task.id}',
              memories.map((m) => m.toJson()).toList());
          return AgentResponse(
            agentId: id,
            role: role,
            success: true,
            data: memories.map((m) => m.toJson()).toList(),
            confidence: 0.8,
            correlationId: task.correlationId,
          );

        case 'important':
          final memories = await memoryStore.important(limit: 5);
          return AgentResponse(
            agentId: id,
            role: role,
            success: true,
            data: memories.map((m) => m.toJson()).toList(),
            confidence: 0.8,
            correlationId: task.correlationId,
          );

        default:
          return AgentResponse(
            agentId: id,
            role: role,
            success: false,
            error: 'Unknown memory action: $action',
            correlationId: task.correlationId,
          );
      }
    });
  }
}
