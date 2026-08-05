import 'knowledge_node_type.dart';

/// A node in the Hermes Knowledge Graph.
///
/// Nodes are lightweight graph references — the canonical entity data lives in
/// the Isar repositories. [entityId] links back to the source entity so the
/// graph can hydrate details on demand without duplicating storage.
class KnowledgeNode {
  /// Stable unique id in the graph: `<type>:<entityId>`.
  final String id;

  /// Entity family this node represents.
  final KnowledgeNodeType type;

  /// Id of the backing entity in its repository (e.g. task id).
  final String entityId;

  /// Display label for the node.
  final String label;

  /// Short description / snippet for search & rendering.
  final String? summary;

  /// Tags attached to the source entity (used for semantic search).
  final List<String> tags;

  /// Optional space scoping (space id the entity belongs to).
  final String? spaceId;

  /// Optional provenance: who/what created the node.
  final String? source;

  /// Last known modification time of the backing entity.
  final DateTime updatedAt;

  /// Extra attributes for rendering/inference (kept JSON-safe).
  final Map<String, dynamic> attributes;

  const KnowledgeNode({
    required this.id,
    required this.type,
    required this.entityId,
    required this.label,
    this.summary,
    this.tags = const [],
    this.spaceId,
    this.source,
    required this.updatedAt,
    this.attributes = const {},
  });

  KnowledgeNode copyWith({
    String? id,
    KnowledgeNodeType? type,
    String? entityId,
    String? label,
    String? summary,
    List<String>? tags,
    String? spaceId,
    String? source,
    DateTime? updatedAt,
    Map<String, dynamic>? attributes,
  }) {
    return KnowledgeNode(
      id: id ?? this.id,
      type: type ?? this.type,
      entityId: entityId ?? this.entityId,
      label: label ?? this.label,
      summary: summary ?? this.summary,
      tags: tags ?? this.tags,
      spaceId: spaceId ?? this.spaceId,
      source: source ?? this.source,
      updatedAt: updatedAt ?? this.updatedAt,
      attributes: attributes ?? this.attributes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'entityId': entityId,
        'label': label,
        'summary': summary,
        'tags': tags,
        'spaceId': spaceId,
        'source': source,
        'updatedAt': updatedAt.toIso8601String(),
        'attributes': attributes,
      };

  factory KnowledgeNode.fromJson(Map<String, dynamic> json) => KnowledgeNode(
        id: json['id'] as String,
        type: KnowledgeNodeType.fromName(json['type'] as String? ?? 'note') ??
            KnowledgeNodeType.note,
        entityId: json['entityId'] as String? ?? (json['id'] as String),
        label: json['label'] as String? ?? '',
        summary: json['summary'] as String?,
        tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
            const [],
        spaceId: json['spaceId'] as String?,
        source: json['source'] as String?,
        updatedAt: DateTime.parse(
          json['updatedAt'] as String? ?? DateTime.now().toIso8601String(),
        ),
        attributes: (json['attributes'] as Map<String, dynamic>?) ?? const {},
      );

  @override
  bool operator ==(Object other) => other is KnowledgeNode && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
