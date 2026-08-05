import 'knowledge_relationship_type.dart';

/// A directed relationship between two [KnowledgeNode]s.
///
/// [sourceId] → [targetId]. [strength] is a 0..1 confidence/weight used by
/// ranking, shortest-path weighting, and inference scoring.
class KnowledgeRelationship {
  /// Unique id: `<sourceId>|<type>|<targetId>`.
  final String id;

  final String sourceId;
  final String targetId;
  final KnowledgeRelationshipType type;

  /// Weight in 0..1 (higher = stronger/more relevant).
  final double strength;

  /// Where this relationship came from: `extracted` (structural, from entity
  /// fields) or `inferred` (produced by relationship inference).
  final String provenance;

  /// Optional context/hint (e.g. matched tag, attribute key).
  final String? context;

  const KnowledgeRelationship({
    required this.id,
    required this.sourceId,
    required this.targetId,
    required this.type,
    this.strength = 1.0,
    this.provenance = 'extracted',
    this.context,
  });

  KnowledgeRelationship copyWith({
    String? id,
    String? sourceId,
    String? targetId,
    KnowledgeRelationshipType? type,
    double? strength,
    String? provenance,
    String? context,
  }) {
    return KnowledgeRelationship(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      targetId: targetId ?? this.targetId,
      type: type ?? this.type,
      strength: strength ?? this.strength,
      provenance: provenance ?? this.provenance,
      context: context ?? this.context,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sourceId': sourceId,
        'targetId': targetId,
        'type': type.name,
        'strength': strength,
        'provenance': provenance,
        'context': context,
      };

  factory KnowledgeRelationship.fromJson(Map<String, dynamic> json) =>
      KnowledgeRelationship(
        id: json['id'] as String,
        sourceId: json['sourceId'] as String,
        targetId: json['targetId'] as String,
        type: KnowledgeRelationshipType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => KnowledgeRelationshipType.relatedTo,
        ),
        strength: (json['strength'] as num?)?.toDouble() ?? 1.0,
        provenance: json['provenance'] as String? ?? 'extracted',
        context: json['context'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      other is KnowledgeRelationship && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
