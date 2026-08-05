import 'knowledge_node.dart';
import 'knowledge_node_type.dart';
import 'knowledge_relationship.dart';
import 'knowledge_relationship_type.dart';

/// An in-memory directed knowledge graph.
///
/// The graph holds lightweight [KnowledgeNode] references and
/// [KnowledgeRelationship] edges. It is built by the [KnowledgeGraphBuilder]
/// from existing Isar repositories (no duplicate storage) and queried by the
/// [KnowledgeQueryEngine] and [DependencyAnalyzer].
class KnowledgeGraph {
  final Map<String, KnowledgeNode> _nodes = {};
  final Map<String, List<KnowledgeRelationship>> _outgoing = {};
  final Map<String, List<KnowledgeRelationship>> _incoming = {};

  KnowledgeGraph();

  int get nodeCount => _nodes.length;
  int get edgeCount =>
      _outgoing.values.fold(0, (sum, list) => sum + list.length);

  /// All nodes.
  List<KnowledgeNode> get nodes => _nodes.values.toList(growable: false);

  /// All relationships (deduplicated by id).
  List<KnowledgeRelationship> get relationships {
    final seen = <String>{};
    final result = <KnowledgeRelationship>[];
    for (final list in _outgoing.values) {
      for (final rel in list) {
        if (seen.add(rel.id)) result.add(rel);
      }
    }
    return result;
  }

  KnowledgeNode? getNode(String id) => _nodes[id];

  bool contains(String id) => _nodes.containsKey(id);

  /// Adds a node (upsert).
  void addNode(KnowledgeNode node) {
    _nodes[node.id] = node;
    _outgoing.putIfAbsent(node.id, () => []);
    _incoming.putIfAbsent(node.id, () => []);
  }

  /// Adds a relationship. Both endpoints must exist; self-loops are ignored.
  void addRelationship(KnowledgeRelationship relationship) {
    if (relationship.sourceId == relationship.targetId) return;
    if (!_nodes.containsKey(relationship.sourceId)) return;
    if (!_nodes.containsKey(relationship.targetId)) return;

    final outgoing = _outgoing[relationship.sourceId]!;
    final existingIndex =
        outgoing.indexWhere((r) => r.id == relationship.id);
    if (existingIndex >= 0) {
      outgoing[existingIndex] = relationship;
    } else {
      outgoing.add(relationship);
    }

    final incoming = _incoming[relationship.targetId]!;
    final inIndex = incoming.indexWhere((r) => r.id == relationship.id);
    if (inIndex >= 0) {
      incoming[inIndex] = relationship;
    } else {
      incoming.add(relationship);
    }
  }

  /// Adds a relationship by source/target/type (convenience).
  void addEdge(
    String sourceId,
    String targetId,
    KnowledgeRelationshipType type, {
    double strength = 1.0,
    String provenance = 'extracted',
    String? context,
  }) {
    addRelationship(
      KnowledgeRelationship(
        id: '$sourceId|${type.name}|$targetId',
        sourceId: sourceId,
        targetId: targetId,
        type: type,
        strength: strength,
        provenance: provenance,
        context: context,
      ),
    );
  }

  /// Outgoing relationships from [nodeId].
  List<KnowledgeRelationship> outgoingOf(String nodeId) =>
      List.unmodifiable(_outgoing[nodeId] ?? const []);

  /// Incoming relationships to [nodeId].
  List<KnowledgeRelationship> incomingOf(String nodeId) =>
      List.unmodifiable(_incoming[nodeId] ?? const []);

  /// Neighbors of [nodeId] (any direction).
  List<KnowledgeNode> neighborsOf(String nodeId) {
    final result = <String>{};
    for (final rel in _outgoing[nodeId] ?? const <KnowledgeRelationship>[]) {
      result.add(rel.targetId);
    }
    for (final rel in _incoming[nodeId] ?? const <KnowledgeRelationship>[]) {
      result.add(rel.sourceId);
    }
    return result
        .map((id) => _nodes[id])
        .whereType<KnowledgeNode>()
        .toList(growable: false);
  }

  /// Nodes of a specific type.
  List<KnowledgeNode> nodesOfType(KnowledgeNodeType type) =>
      _nodes.values.where((n) => n.type == type).toList(growable: false);

  /// Relationships of a specific type.
  List<KnowledgeRelationship> relationshipsOfType(
    KnowledgeRelationshipType type,
  ) =>
      relationships.where((r) => r.type == type).toList(growable: false);

  /// Removes a node and all incident edges.
  void removeNode(String id) {
    _nodes.remove(id);
    _outgoing.remove(id);
    _incoming.remove(id);
    // Clean edges referencing the removed node.
    for (final key in _outgoing.keys.toList()) {
      _outgoing[key] = _outgoing[key]!
          .where((r) => r.sourceId != id && r.targetId != id)
          .toList();
    }
    for (final key in _incoming.keys.toList()) {
      _incoming[key] = _incoming[key]!
          .where((r) => r.sourceId != id && r.targetId != id)
          .toList();
    }
  }

  Map<String, dynamic> toJson() => {
        'nodes': nodes.map((n) => n.toJson()).toList(),
        'relationships': relationships.map((r) => r.toJson()).toList(),
      };

  factory KnowledgeGraph.fromJson(Map<String, dynamic> json) {
    final graph = KnowledgeGraph();
    for (final nodeJson in json['nodes'] as List<dynamic>? ?? const []) {
      graph.addNode(KnowledgeNode.fromJson(nodeJson as Map<String, dynamic>));
    }
    for (final relJson
        in json['relationships'] as List<dynamic>? ?? const []) {
      graph.addRelationship(
        KnowledgeRelationship.fromJson(relJson as Map<String, dynamic>),
      );
    }
    return graph;
  }
}
