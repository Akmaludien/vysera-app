import 'base_entity.dart';

class NoteEntity extends BaseEntity {
  final String title;
  final String content;
  final String? spaceId;
  final List<String> tags;
  final bool isPinned;

  const NoteEntity({
    required super.id,
    required this.title,
    this.content = '',
    this.spaceId,
    this.tags = const [],
    this.isPinned = false,
    required super.createdAt,
    required super.updatedAt,
  });

  NoteEntity copyWith({
    String? title,
    String? content,
    String? spaceId,
    List<String>? tags,
    bool? isPinned,
    DateTime? updatedAt,
  }) {
    return NoteEntity(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      spaceId: spaceId ?? this.spaceId,
      tags: tags ?? this.tags,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'spaceId': spaceId,
    'tags': tags,
    'isPinned': isPinned,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory NoteEntity.fromJson(Map<String, dynamic> json) => NoteEntity(
    id: json['id'] as String,
    title: json['title'] as String? ?? 'Untitled Note',
    content: json['content'] as String? ?? '',
    spaceId: json['spaceId'] as String?,
    tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    isPinned: json['isPinned'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
    updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
  );
}
