import 'package:isar/isar.dart';
import '../../../../domain/entities/conversation_entity.dart';
import '../../../../domain/repositories/conversation_repository.dart';
import '../models/conversation_model.dart';
import '../fast_hash.dart';

class IsarConversationRepository implements ConversationRepository {
  final Isar isar;

  IsarConversationRepository(this.isar);

  @override
  Future<List<ConversationEntity>> getConversations({String? spaceId}) async {
    final models = await isar.conversationModels.where().findAll();
    if (models.isEmpty) {
      final defaultConv = ConversationEntity(
        id: 'conv_1',
        title: 'Weekly Roadmap Review Chat',
        spaceId: 'spc_q4_strategy',
        messages: [
          ChatMessageEntity(
            id: 'msg_1',
            role: MessageRole.user,
            content: 'Run weekly review for Q4 Strategy space.',
            timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
          ),
          ChatMessageEntity(
            id: 'msg_2',
            role: MessageRole.assistant,
            content: '📊 **Weekly Review**: You have 2 focus tasks in progress and 1 pinned note.',
            executedTool: 'weekly_review',
            timestamp: DateTime.now().subtract(const Duration(minutes: 9)),
          ),
        ],
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
        updatedAt: DateTime.now(),
      );
      await saveConversation(defaultConv);
      return [defaultConv];
    }
    final convs = models.map((m) => m.toEntity()).toList();
    if (spaceId == null) return convs;
    return convs.where((c) => c.spaceId == spaceId).toList();
  }

  @override
  Future<ConversationEntity?> getConversationById(String id) async {
    final model = await isar.conversationModels.get(fastHash(id));
    return model?.toEntity();
  }

  @override
  Future<ConversationEntity> saveConversation(ConversationEntity conversation) async {
    final model = ConversationModel.fromEntity(conversation);
    await isar.writeTxn(() async {
      await isar.conversationModels.put(model);
    });
    return conversation;
  }

  @override
  Future<void> deleteConversation(String id) async {
    await isar.writeTxn(() async {
      await isar.conversationModels.delete(fastHash(id));
    });
  }
}
