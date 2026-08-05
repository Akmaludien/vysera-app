import 'base_entity.dart';

enum MessageRole { user, assistant, system }

class ChatMessageEntity {
  final String id;
  final MessageRole role;
  final String content;
  final String? executedTool;
  final DateTime timestamp;

  const ChatMessageEntity({
    required this.id,
    required this.role,
    required this.content,
    this.executedTool,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'content': content,
        'executedTool': executedTool,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ChatMessageEntity.fromJson(Map<String, dynamic> json) => ChatMessageEntity(
        id: json['id'] as String,
        role: MessageRole.values.firstWhere((r) => r.name == json['role'], orElse: () => MessageRole.user),
        content: json['content'] as String? ?? '',
        executedTool: json['executedTool'] as String?,
        timestamp: DateTime.parse(json['timestamp'] as String? ?? DateTime.now().toIso8601String()),
      );
}

class ConversationEntity extends BaseEntity {
  final String title;
  final String? spaceId;
  final List<ChatMessageEntity> messages;

  const ConversationEntity({
    required super.id,
    required this.title,
    this.spaceId,
    this.messages = const [],
    required super.createdAt,
    required super.updatedAt,
  });

  ConversationEntity copyWith({
    String? title,
    String? spaceId,
    List<ChatMessageEntity>? messages,
    DateTime? updatedAt,
  }) {
    return ConversationEntity(
      id: id,
      title: title ?? this.title,
      spaceId: spaceId ?? this.spaceId,
      messages: messages ?? this.messages,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'spaceId': spaceId,
        'messages': messages.map((m) => m.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ConversationEntity.fromJson(Map<String, dynamic> json) => ConversationEntity(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'New Conversation',
        spaceId: json['spaceId'] as String?,
        messages: (json['messages'] as List<dynamic>?)?.map((e) => ChatMessageEntity.fromJson(e as Map<String, dynamic>)).toList() ?? [],
        createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
      );
}
