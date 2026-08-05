import '../models/knowledge_exception.dart';
import '../models/knowledge_graph.dart';
import '../models/knowledge_node.dart';
import '../models/knowledge_node_type.dart';
import '../models/knowledge_path.dart';
import '../models/knowledge_relationship.dart';
import '../models/knowledge_relationship_type.dart';

/// Query engine over the in-memory [KnowledgeGraph].
///
/// Provides:
///   * **Graph traversal** — BFS (broad context) and DFS (deep path tracing),
///     optionally filtered by relationship type and max depth.
///   * **Semantic search** — keyword scoring over labels, summaries, tags and
///     attributes, returning ranked [KnowledgeNode]s. (Embeddings are not
///     implemented yet — this is a lexical similarity fallback that keeps the
///     engine future-ready for GraphRAG.)
///   * **Shortest path** — unweighted BFS shortest hop path between two nodes,
///     plus a weighted variant using relationship strength.
class KnowledgeQueryEngine {
  final KnowledgeGraph graph;

  KnowledgeQueryEngine(this.graph);

  /// Returns a single node by id.
  KnowledgeNode getNode(String id) {
    final node = graph.getNode(id);
    if (node == null) throw KnowledgeNodeNotFoundException(id);
    return node;
  }

  /// BFS traversal from [startId], returning reachable nodes with the edge
  /// used to reach them. [maxDepth] bounds the search (default unlimited).
  /// When [relationshipTypes] is non-empty, only those edge types are followed.
  List<TraversalStep> bfs(
    String startId, {
    int maxDepth = -1,
    List<KnowledgeRelationshipType> relationshipTypes = const [],
  }) {
    if (!graph.contains(startId)) throw KnowledgeNodeNotFoundException(startId);

    final visited = <String>{startId};
    final queue = <_QueueEntry>[
      _QueueEntry(startId, null, 0),
    ];
    final result = <TraversalStep>[
      TraversalStep(node: graph.getNode(startId)!),
    ];

    var head = 0;
    while (head < queue.length) {
      final entry = queue[head++];
      if (maxDepth >= 0 && entry.depth >= maxDepth) continue;

      for (final rel in graph.outgoingOf(entry.nodeId)) {
        if (relationshipTypes.isNotEmpty &&
            !relationshipTypes.contains(rel.type)) {
          continue;
        }
        if (visited.contains(rel.targetId)) continue;
        visited.add(rel.targetId);
        queue.add(_QueueEntry(rel.targetId, rel, entry.depth + 1));
        result.add(
          TraversalStep(node: graph.getNode(rel.targetId)!, via: rel),
        );
      }
    }
    return result;
  }

  /// DFS traversal from [startId]. Same filtering options as [bfs].
  List<TraversalStep> dfs(
    String startId, {
    int maxDepth = -1,
    List<KnowledgeRelationshipType> relationshipTypes = const [],
  }) {
    if (!graph.contains(startId)) throw KnowledgeNodeNotFoundException(startId);

    final visited = <String>{};
    final result = <TraversalStep>[];
    _dfs(
      nodeId: startId,
      visited: visited,
      result: result,
      depth: 0,
      via: null,
      maxDepth: maxDepth,
      relationshipTypes: relationshipTypes,
    );
    return result;
  }

  void _dfs({
    required String nodeId,
    required Set<String> visited,
    required List<TraversalStep> result,
    required int depth,
    required KnowledgeRelationship? via,
    required int maxDepth,
    required List<KnowledgeRelationshipType> relationshipTypes,
  }) {
    if (visited.contains(nodeId)) return;
    visited.add(nodeId);
    result.add(TraversalStep(node: graph.getNode(nodeId)!, via: via));
    if (maxDepth >= 0 && depth >= maxDepth) return;

    for (final rel in graph.outgoingOf(nodeId)) {
      if (relationshipTypes.isNotEmpty &&
          !relationshipTypes.contains(rel.type)) {
        continue;
      }
      _dfs(
        nodeId: rel.targetId,
        visited: visited,
        result: result,
        depth: depth + 1,
        via: rel,
        maxDepth: maxDepth,
        relationshipTypes: relationshipTypes,
      );
    }
  }

  /// Semantic (keyword) search across the graph.
  ///
  /// Scores each node by how many query terms appear in its label, summary,
  /// tags and attributes. Returns ranked results; [type] optionally filters by
  /// node type, [limit] caps the result size. Future GraphRAG can replace the
  /// scoring function without changing the API.
  List<KnowledgeNode> semanticSearch(
    String query, {
    KnowledgeNodeType? type,
    int limit = 20,
    double minimumScore = 0.0,
  }) {
    final terms = query
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.length >= 2)
        .toList();
    if (terms.isEmpty) return const [];

    final scored = <_ScoredNode>[];
    for (final node in graph.nodes) {
      if (type != null && node.type != type) continue;
      final score = _scoreNode(node, terms);
      if (score <= 0) continue;
      scored.add(_ScoredNode(node, score));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored
        .where((s) => s.score >= minimumScore)
        .take(limit)
        .map((s) => s.node)
        .toList(growable: false);
  }

  /// Shortest path (fewest hops) between [startId] and [endId] using BFS.
  /// Returns an empty [KnowledgePath] when no path exists.
  KnowledgePath shortestPath(
    String startId,
    String endId, {
    List<KnowledgeRelationshipType> relationshipTypes = const [],
  }) {
    if (!graph.contains(startId)) throw KnowledgeNodeNotFoundException(startId);
    if (!graph.contains(endId)) throw KnowledgeNodeNotFoundException(endId);
    if (startId == endId) {
      return KnowledgePath(
        nodes: [graph.getNode(startId)!],
        edges: const [],
      );
    }

    final visited = <String>{startId};
    final parent = <String, _ParentEntry>{};
    final queue = <String>[startId];
    var head = 0;
    var found = false;

    while (head < queue.length) {
      final current = queue[head++];
      for (final rel in graph.outgoingOf(current)) {
        if (relationshipTypes.isNotEmpty &&
            !relationshipTypes.contains(rel.type)) {
          continue;
        }
        if (visited.contains(rel.targetId)) continue;
        visited.add(rel.targetId);
        parent[rel.targetId] = _ParentEntry(current, rel);
        if (rel.targetId == endId) {
          found = true;
          break;
        }
        queue.add(rel.targetId);
      }
      if (found) break;
    }

    if (!found) return const KnowledgePath(nodes: [], edges: []);

    // Reconstruct path end → start.
    final nodeIds = <String>[endId];
    final edges = <KnowledgeRelationship>[];
    var currentId = endId;
    while (currentId != startId) {
      final entry = parent[currentId]!;
      edges.insert(0, entry.rel);
      nodeIds.insert(0, entry.sourceId);
      currentId = entry.sourceId;
    }

    return KnowledgePath(
      nodes: nodeIds.map((id) => graph.getNode(id)!).toList(),
      edges: edges,
    );
  }

  /// Weighted shortest path — minimizes the number of hops, then maximizes
  /// cumulative relationship strength for equal-length candidates.
  KnowledgePath bestPath(
    String startId,
    String endId, {
    List<KnowledgeRelationshipType> relationshipTypes = const [],
  }) {
    final candidates = <KnowledgePath>[];
    // Enumerate a bounded set of simple paths (up to 5 hops) and pick the one
    // with the highest total strength for the shortest length.
    final all = _enumeratePaths(
      startId,
      endId,
      relationshipTypes: relationshipTypes,
      maxLength: 6,
      maxPaths: 50,
    );
    candidates.addAll(all);
    if (candidates.isEmpty) return const KnowledgePath(nodes: [], edges: []);

    candidates.sort((a, b) {
      final byLength = a.length.compareTo(b.length);
      if (byLength != 0) return byLength;
      return b.totalStrength.compareTo(a.totalStrength);
    });
    return candidates.first;
  }

  List<KnowledgePath> _enumeratePaths(
    String startId,
    String endId, {
    required List<KnowledgeRelationshipType> relationshipTypes,
    required int maxLength,
    required int maxPaths,
  }) {
    final result = <KnowledgePath>[];
    _walk(
      current: startId,
      endId: endId,
      relationshipTypes: relationshipTypes,
      visited: {startId},
      nodePath: <KnowledgeNode>[graph.getNode(startId)!],
      edgePath: <KnowledgeRelationship>[],
      result: result,
      maxLength: maxLength,
      maxPaths: maxPaths,
    );
    return result;
  }

  void _walk({
    required String current,
    required String endId,
    required List<KnowledgeRelationshipType> relationshipTypes,
    required Set<String> visited,
    required List<KnowledgeNode> nodePath,
    required List<KnowledgeRelationship> edgePath,
    required List<KnowledgePath> result,
    required int maxLength,
    required int maxPaths,
  }) {
    if (result.length >= maxPaths) return;
    if (current == endId) {
      result.add(KnowledgePath(nodes: List.of(nodePath), edges: List.of(edgePath)));
      return;
    }
    if (edgePath.length >= maxLength) return;

    for (final rel in graph.outgoingOf(current)) {
      if (relationshipTypes.isNotEmpty &&
          !relationshipTypes.contains(rel.type)) {
        continue;
      }
      if (visited.contains(rel.targetId)) continue;
      visited.add(rel.targetId);
      nodePath.add(graph.getNode(rel.targetId)!);
      edgePath.add(rel);
      _walk(
        current: rel.targetId,
        endId: endId,
        relationshipTypes: relationshipTypes,
        visited: visited,
        nodePath: nodePath,
        edgePath: edgePath,
        result: result,
        maxLength: maxLength,
        maxPaths: maxPaths,
      );
      edgePath.removeLast();
      nodePath.removeLast();
      visited.remove(rel.targetId);
    }
  }

  double _scoreNode(KnowledgeNode node, List<String> terms) {
    final label = node.label.toLowerCase();
    final summary = (node.summary ?? '').toLowerCase();
    final tags = node.tags.map((t) => t.toLowerCase()).join(' ');
    final attrs = node.attributes.values
        .map((v) => v.toString().toLowerCase())
        .join(' ');

    var score = 0.0;
    for (final term in terms) {
      if (label.contains(term)) score += 3.0;
      if (summary.contains(term)) score += 1.5;
      if (tags.contains(term)) score += 1.0;
      if (attrs.contains(term)) score += 0.5;
      if (label == term) score += 2.0; // exact label hit
    }
    return score;
  }
}

class _QueueEntry {
  final String nodeId;
  final KnowledgeRelationship? rel;
  final int depth;
  _QueueEntry(this.nodeId, this.rel, this.depth);
}

class _ParentEntry {
  final String sourceId;
  final KnowledgeRelationship rel;
  _ParentEntry(this.sourceId, this.rel);
}

class _ScoredNode {
  final KnowledgeNode node;
  final double score;
  _ScoredNode(this.node, this.score);
}
