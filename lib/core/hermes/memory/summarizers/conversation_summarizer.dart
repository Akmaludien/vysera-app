import '../../../domain/entities/conversation_entity.dart';
import '../models/memory_entry.dart';
import '../models/memory_type.dart';
import '../stores/memory_store.dart';

class ConversationSummarizer {
  final MemoryStore memoryStore;
  final int threshold; // Max messages threshold before rolling summary

  ConversationSummarizer({
    required this.memoryStore,
    this.threshold = 10,
  });

  bool shouldSummarize(ConversationEntity conversation) {
    return conversation.messages.length >= threshold;
  }

  Future<MemoryEntry?> summarizeAndPersist(ConversationEntity conversation) async {
    if (!shouldSummarize(conversation)) return null;

    final messageSnippets = conversation.messages
        .take(10)
        .map((m) => '[${m.role.name}]: ${m.content}')
        .join('\n');

    final summaryContent = 'Rolling Summary for "${conversation.title}":\n$messageSnippets';

    final entry = MemoryEntry(
      id: 'summary_${conversation.id}_${DateTime.now().millisecondsSinceEpoch}',
      type: MemoryType.summary,
      title: 'Conversation Summary: ${conversation.title}',
      content: summaryContent,
      summary: 'Summary of past ${conversation.messages.length} messages in ${conversation.title}',
      tags: ['conversation', 'rolling_summary'],
      source: 'ConversationSummarizer',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      importanceScore: 0.8,
      lastAccessed: DateTime.now(),
      metadata: {'conversationId': conversation.id},
    );

    await memoryStore.save(entry);
    return entry;
  }
}
