import 'knowledge_node.dart';
import 'knowledge_relationship.dart';

/// A traversable path through the knowledge graph: an ordered list of nodes
/// and the relationships connecting consecutive nodes.
class KnowledgePath {
  final List<KnowledgeNode> nodes;
  final List<KnowledgeRelationship> edges;

  const KnowledgePath({required this.nodes, required this.edges});

  /// Total accumulated strength (higher is better for relevance paths).
  double get totalStrength =>
      edges.fold(0.0, (sum, e) => sum + e.strength);

  /// Number of hops.
  int get length => edges.length;

  /// Whether the path has at least one node.
  bool get isNotEmpty => nodes.isNotEmpty;

  bool get isEmpty => nodes.isEmpty;

  /// Compact plain-text rendering of the path, e.g.
  /// `Space:Work → contains → Task:Plan → dependsOn → Note:Research`.
  String render() {
    if (nodes.isEmpty) return '(empty path)';
    final buffer = StringBuffer(nodes.first.label);
    for (var i = 0; i < edges.length; i++) {
      buffer.write(' --${edges[i].type.name}--> ');
      if (i + 1 < nodes.length) buffer.write(nodes[i + 1].label);
    }
    return buffer.toString();
  }

  Map<String, dynamic> toJson() => {
        'nodes': nodes.map((n) => n.toJson()).toList(),
        'edges': edges.map((e) => e.toJson()).toList(),
        'length': length,
        'totalStrength': totalStrength,
      };
}

/// A single step returned by graph traversal (BFS/DFS), pairing a node with
/// the relationship used to reach it.
class TraversalStep {
  final KnowledgeNode node;
  final KnowledgeRelationship? via;

  const TraversalStep({required this.node, this.via});

  Map<String, dynamic> toJson() => {
        'node': node.toJson(),
        'via': via?.toJson(),
      };
}
