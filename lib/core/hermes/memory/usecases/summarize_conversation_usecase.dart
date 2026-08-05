import '../../../domain/entities/conversation_entity.dart';
import '../models/memory_entry.dart';
import '../summarizers/conversation_summarizer.dart';

class SummarizeConversationUseCase {
  final ConversationSummarizer summarizer;

  SummarizeConversationUseCase(this.summarizer);

  Future<MemoryEntry?> execute(ConversationEntity conversation) {
    return summarizer.summarizeAndPersist(conversation);
  }
}
