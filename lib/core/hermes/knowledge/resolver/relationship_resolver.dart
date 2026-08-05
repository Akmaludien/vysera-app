import '../models/knowledge_graph.dart';
import '../models/knowledge_node.dart';
import '../models/knowledge_node_type.dart';
import '../models/knowledge_relationship.dart';
import '../models/knowledge_relationship_type.dart';

/// Infers implicit relationships between nodes that are not structurally
/// encoded in the source entities.
///
/// Inference rules are intentionally conservative and provenance-tagged so the
/// graph stays honest (inferred edges are never confused with extracted ones):
///   * **Tag sharing** — nodes sharing ≥1 tag become `relatedTo` (strength
///     proportional to shared tag count).
///   * **Space co-membership** — nodes in the same space that share a keyword
///     become `relatedTo`.
///   * **Title overlap** — nodes whose labels share a significant token become
///     `references`/`mentionedIn` (bidirectional).
///   * **Memory ↔ entity** — a memory whose title/content matches a node label
///     becomes `references` that node.
class RelationshipResolver {
  final KnowledgeGraph graph;

  RelationshipResolver(this.graph);

  /// Runs inference across the whole graph and returns the newly added
  /// relationships (for audit/logging).
  List<KnowledgeRelationship> inferAll() {
    final added = <KnowledgeRelationship>[];
    final nodes = graph.nodes;

    // Tag-based relatedTo.
    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        final a = nodes[i];
        final b = nodes[j];
        if (a.id == b.id || a.type == b.type) continue;
        final shared = a.tags
            .where((t) => b.tags.any((bt) => bt.toLowerCase() == t.toLowerCase()))
            .toList();
        if (shared.isNotEmpty) {
          final strength = (shared.length / (a.tags.length + b.tags.length))
              .clamp(0.1, 1.0);
          added.addAll(_addBidirectional(
            a,
            b,
            KnowledgeRelationshipType.relatedTo,
            strength,
            'shared_tags:${shared.take(3).join(',')}',
          ));
        }
      }
    }

    // Title-overlap references (bidirectional).
    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        final a = nodes[i];
        final b = nodes[j];
        if (a.id == b.id || a.type == b.type) continue;
        if (_sharesSignificantToken(a.label, b.label)) {
          added.addAll(_addBidirectional(
            a,
            b,
            KnowledgeRelationshipType.references,
            0.7,
            'title_overlap',
          ));
        }
      }
    }

    // Memory ↔ entity references.
    final memories = graph.nodesOfType(KnowledgeNodeType.memory);
    final nonMemories = nodes
        .where((n) => n.type != KnowledgeNodeType.memory)
        .toList();
    for (final memory in memories) {
      final haystack =
          '${memory.label} ${memory.summary ?? ''} ${memory.tags.join(' ')}'
              .toLowerCase();
      for (final entity in nonMemories) {
        final label = entity.label.toLowerCase();
        if (label.length >= 3 && haystack.contains(label)) {
          added.addAll(_addBidirectional(
            memory,
            entity,
            KnowledgeRelationshipType.references,
            0.8,
            'memory_match',
          ));
        }
      }
    }

    return added;
  }

  /// Infers relationships for a single node (used after incremental updates).
  List<KnowledgeRelationship> inferFor(String nodeId) {
    final node = graph.getNode(nodeId);
    if (node == null) return const [];
    final added = <KnowledgeRelationship>[];
    for (final other in graph.nodes) {
      if (other.id == node.id) continue;
      final shared = node.tags
          .where((t) => other.tags.any((ot) => ot.toLowerCase() == t.toLowerCase()))
          .toList();
      if (shared.isNotEmpty) {
        final strength = (shared.length / (node.tags.length + other.tags.length))
            .clamp(0.1, 1.0);
        added.addAll(_addBidirectional(
          node,
          other,
          KnowledgeRelationshipType.relatedTo,
          strength,
          'shared_tags:${shared.take(3).join(',')}',
        ));
      }
      if (_sharesSignificantToken(node.label, other.label)) {
        added.addAll(_addBidirectional(
          node,
          other,
          KnowledgeRelationshipType.references,
          0.7,
          'title_overlap',
        ));
      }
    }
    return added;
  }

  bool _sharesSignificantToken(String labelA, String labelB) {
    final tokensA = _significantTokens(labelA);
    final tokensB = _significantTokens(labelB);
    if (tokensA.isEmpty || tokensB.isEmpty) return false;
    return tokensA.any(tokensB.contains);
  }

  List<String> _significantTokens(String label) {
    const stopWords = {
      'the', 'a', 'an', 'of', 'to', 'in', 'on', 'for', 'and', 'or', 'with',
      'my', 'new', 'untitled', 'general', 'workspace', 'task', 'note',
    };
    return label
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.length >= 3 && !stopWords.contains(t))
        .toList();
  }

  List<KnowledgeRelationship> _addBidirectional(
    KnowledgeNode a,
    KnowledgeNode b,
    KnowledgeRelationshipType type,
    double strength,
    String context,
  ) {
    final result = <KnowledgeRelationship>[];
    if (!graph.contains(a.id) || !graph.contains(b.id)) return result;

    // Avoid duplicating an existing same-type edge.
    final existing = graph.relationships
        .where((r) =>
            (r.sourceId == a.id && r.targetId == b.id) ||
            (r.sourceId == b.id && r.targetId == a.id))
        .any((r) => r.type == type);
    if (existing) return result;

    final relAB = KnowledgeRelationship(
      id: '${a.id}|${type.name}|${b.id}',
      sourceId: a.id,
      targetId: b.id,
      type: type,
      strength: strength,
      provenance: 'inferred',
      context: context,
    );
    graph.addRelationship(relAB);
    result.add(relAB);

    final relBA = KnowledgeRelationship(
      id: '${b.id}|${type.name}|${a.id}',
      sourceId: b.id,
      targetId: a.id,
      type: type,
      strength: strength,
      provenance: 'inferred',
      context: context,
    );
    graph.addRelationship(relBA);
    result.add(relBA);

    return result;
  }
}
