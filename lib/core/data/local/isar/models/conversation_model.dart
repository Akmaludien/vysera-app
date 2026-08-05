import 'package:isar/isar.dart';
import '../../../../domain/entities/conversation_entity.dart';
import '../fast_hash.dart';

part 'conversation_model.g.dart';

@embedded
class ChatMessageModel {
  String? id;

  @enumerated
  MessageRole role = MessageRole.user;

  String? content;
  String? executedTool;
  DateTime? timestamp;

  ChatMessageModel({
    this.id,
    this.role = MessageRole.user,
    this.content,
    this.executedTool,
    this.timestamp,
  });

  factory ChatMessageModel.fromEntity(ChatMessageEntity entity) {
    return ChatMessageModel(
      id: entity.id,
      role: entity.role,
      content: entity.content,
      executedTool: entity.executedTool,
      timestamp: entity.timestamp,
    );
  }

  ChatMessageEntity toEntity() {
    return ChatMessageEntity(
      id: id ?? '',
      role: role,
      content: content ?? '',
      executedTool: executedTool,
      timestamp: timestamp ?? DateTime.now(),
    );
  }
}

@collection
class ConversationModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String title;
  final String? spaceId;
  final List<ChatMessageModel> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  ConversationModel({
    required this.id,
    required this.title,
    this.spaceId,
    this.messages = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConversationModel.fromEntity(ConversationEntity entity) {
    return ConversationModel(
      id: entity.id,
      title: entity.title,
      spaceId: entity.spaceId,
      messages: entity.messages.map((m) => ChatMessageModel.fromEntity(m)).toList(),
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  ConversationEntity toEntity() {
    return ConversationEntity(
      id: id,
      title: title,
      spaceId: spaceId,
      messages: messages.map((m) => m.toEntity()).toList(),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
