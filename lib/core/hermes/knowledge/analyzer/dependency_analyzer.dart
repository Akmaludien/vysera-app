import '../models/knowledge_dependency.dart';
import '../models/knowledge_graph.dart';
import '../models/knowledge_node.dart';
import '../models/knowledge_relationship_type.dart';

/// Analyzes dependency structure of the [KnowledgeGraph]:
///   * **Dependency analysis** — for a given node, what it depends on
///     (`dependsOn` outgoing) and what depends on it (incoming `dependsOn`).
///   * **Orphan detection** — nodes with no incoming edges (nothing links to
///     them); they are disconnected from the rest of the graph.
///   * **Cycle detection** — circular `dependsOn` chains via DFS.
class DependencyAnalyzer {
  final KnowledgeGraph graph;

  DependencyAnalyzer(this.graph);

  /// Dependencies (outgoing `dependsOn`) and dependents (incoming `dependsOn`)
  /// for [nodeId].
  DependencyInfo analyze(String nodeId) {
    final node = graph.getNode(nodeId);
    if (node == null) {
      return DependencyInfo(nodeId: nodeId);
    }

    final dependencies = graph
        .outgoingOf(nodeId)
        .where((r) => r.type == KnowledgeRelationshipType.dependsOn)
        .map((r) => graph.getNode(r.targetId))
        .whereType<KnowledgeNode>()
        .toList(growable: false);

    final dependents = graph
        .incomingOf(nodeId)
        .where((r) => r.type == KnowledgeRelationshipType.dependsOn)
        .map((r) => graph.getNode(r.sourceId))
        .whereType<KnowledgeNode>()
        .toList(growable: false);

    return DependencyInfo(
      nodeId: nodeId,
      dependencies: dependencies,
      dependents: dependents,
    );
  }

  /// Returns all `dependsOn` edges in the graph as a dependency summary map.
  Map<String, List<String>> dependencyMap() {
    final map = <String, List<String>>{};
    for (final rel in graph.relationshipsOfType(
      KnowledgeRelationshipType.dependsOn,
    )) {
      map.putIfAbsent(rel.sourceId, () => []).add(rel.targetId);
    }
    return map;
  }

  /// Nodes with no incoming relationships — nothing references, contains, or
  /// depends on them.
  OrphanReport detectOrphans() {
    final orphans = <KnowledgeNode>[];
    for (final node in graph.nodes) {
      if (graph.incomingOf(node.id).isEmpty) {
        orphans.add(node);
      }
    }
    return OrphanReport(orphans: orphans, totalNodes: graph.nodeCount);
  }

  /// Detects cycles in the `dependsOn` relationship using iterative DFS.
  List<DependencyCycle> detectCycles() {
    final adjacency = dependencyMap();
    final state = <String, int>{}; // 0=unvisited, 1=in-stack, 2=done
    final stack = <String>[];
    final cycles = <DependencyCycle>[];

    void visit(String nodeId) {
      state[nodeId] = 1;
      stack.add(nodeId);
      for (final next in adjacency[nodeId] ?? const <String>[]) {
        final s = state[next] ?? 0;
        if (s == 0) {
          visit(next);
        } else if (s == 1) {
          // Found a back edge → extract the cycle from the stack.
          final start = stack.indexOf(next);
          if (start >= 0) {
            cycles.add(DependencyCycle(List.of(stack.sublist(start))));
          }
        }
      }
      stack.removeLast();
      state[nodeId] = 2;
    }

    for (final nodeId in graph.nodes.map((n) => n.id)) {
      if ((state[nodeId] ?? 0) == 0) visit(nodeId);
    }

    return cycles;
  }

  /// Nodes that are transitively reachable from [nodeId] via `dependsOn`
  /// (direct and indirect dependencies).
  List<KnowledgeNode> transitiveDependencies(String nodeId) {
    final result = <String>{};
    final queue = <String>[];
    final direct = graph
        .outgoingOf(nodeId)
        .where((r) => r.type == KnowledgeRelationshipType.dependsOn)
        .map((r) => r.targetId)
        .toList();
    queue.addAll(direct);
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      if (!result.add(current)) continue;
      final next = graph
          .outgoingOf(current)
          .where((r) => r.type == KnowledgeRelationshipType.dependsOn)
          .map((r) => r.targetId)
          .toList();
      queue.addAll(next);
    }
    return result
        .map((id) => graph.getNode(id))
        .whereType<KnowledgeNode>()
        .toList(growable: false);
  }
}
