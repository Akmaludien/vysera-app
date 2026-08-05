import '../entities/conversation_entity.dart';

abstract class ConversationRepository {
  Future<List<ConversationEntity>> getConversations({String? spaceId});
  Future<ConversationEntity?> getConversationById(String id);
  Future<ConversationEntity> saveConversation(ConversationEntity conversation);
  Future<void> deleteConversation(String id);
}
