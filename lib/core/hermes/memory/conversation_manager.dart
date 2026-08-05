import '../../domain/entities/conversation_entity.dart';
import '../../domain/repositories/conversation_repository.dart';

class ConversationManager {
  final ConversationRepository conversationRepo;

  ConversationManager(this.conversationRepo);

  Future<ConversationEntity> getOrCreateConversation(String? id, {String title = 'Hermes Workspace Session'}) async {
    if (id != null && id.isNotEmpty) {
      final existing = await conversationRepo.getConversationById(id);
      if (existing != null) return existing;
    }
    final newConversation = ConversationEntity(
      id: id ?? 'conv_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      messages: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return await conversationRepo.saveConversation(newConversation);
  }

  Future<ConversationEntity> appendMessages({
    required String conversationId,
    required String userPrompt,
    required String hermesResponse,
    String? executedTool,
  }) async {
    final existing = await conversationRepo.getConversationById(conversationId);
    final currentMessages = existing?.messages ?? [];

    final userMsg = ChatMessageEntity(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}_user',
      role: MessageRole.user,
      content: userPrompt,
      timestamp: DateTime.now(),
    );

    final hermesMsg = ChatMessageEntity(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}_assistant',
      role: MessageRole.assistant,
      content: hermesResponse,
      executedTool: executedTool,
      timestamp: DateTime.now().add(const Duration(milliseconds: 10)),
    );

    final updatedConversation = ConversationEntity(
      id: conversationId,
      title: existing?.title ?? 'Hermes Workspace Session',
      spaceId: existing?.spaceId,
      messages: [...currentMessages, userMsg, hermesMsg],
      createdAt: existing?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return await conversationRepo.saveConversation(updatedConversation);
  }

  Future<void> clearConversation(String conversationId) async {
    await conversationRepo.deleteConversation(conversationId);
  }
}
