import 'memory_type.dart';

class MemoryEntry {
  final String id;
  final MemoryType type;
  final String title;
  final String content;
  final String? summary;
  final List<String> tags;
  final String source;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double importanceScore; // 0.0 - 1.0
  final int accessCount;
  final DateTime lastAccessed;
  final Map<String, dynamic> metadata;

  const MemoryEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    this.summary,
    this.tags = const [],
    this.source = 'system',
    required this.createdAt,
    required this.updatedAt,
    this.importanceScore = 0.5,
    this.accessCount = 0,
    required this.lastAccessed,
    this.metadata = const {},
  });

  MemoryEntry copyWith({
    String? id,
    MemoryType? type,
    String? title,
    String? content,
    String? summary,
    List<String>? tags,
    String? source,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? importanceScore,
    int? accessCount,
    DateTime? lastAccessed,
    Map<String, dynamic>? metadata,
  }) {
    return MemoryEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      tags: tags ?? this.tags,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      importanceScore: importanceScore ?? this.importanceScore,
      accessCount: accessCount ?? this.accessCount,
      lastAccessed: lastAccessed ?? this.lastAccessed,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'content': content,
        'summary': summary,
        'tags': tags,
        'source': source,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'importanceScore': importanceScore,
        'accessCount': accessCount,
        'lastAccessed': lastAccessed.toIso8601String(),
        'metadata': metadata,
      };

  factory MemoryEntry.fromJson(Map<String, dynamic> json) => MemoryEntry(
        id: json['id'] as String,
        type: MemoryType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => MemoryType.fact,
        ),
        title: json['title'] as String? ?? '',
        content: json['content'] as String? ?? '',
        summary: json['summary'] as String?,
        tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
        source: json['source'] as String? ?? 'system',
        createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
        importanceScore: (json['importanceScore'] as num?)?.toDouble() ?? 0.5,
        accessCount: json['accessCount'] as int? ?? 0,
        lastAccessed: DateTime.parse(json['lastAccessed'] as String? ?? DateTime.now().toIso8601String()),
        metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
      );
}
