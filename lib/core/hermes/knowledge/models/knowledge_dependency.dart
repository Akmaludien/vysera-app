import 'knowledge_node.dart';

/// Result of dependency analysis for a single node: what it depends on and
/// what depends on it.
class DependencyInfo {
  final String nodeId;
  final List<KnowledgeNode> dependencies;
  final List<KnowledgeNode> dependents;

  const DependencyInfo({
    required this.nodeId,
    this.dependencies = const [],
    this.dependents = const [],
  });

  bool get hasDependencies => dependencies.isNotEmpty;
  bool get hasDependents => dependents.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'nodeId': nodeId,
        'dependencies': dependencies.map((n) => n.toJson()).toList(),
        'dependents': dependents.map((n) => n.toJson()).toList(),
      };
}

/// Nodes that have no incoming relationships (nothing depends on/links to
/// them) and are therefore "orphaned" from the rest of the graph.
class OrphanReport {
  final List<KnowledgeNode> orphans;
  final int totalNodes;

  const OrphanReport({required this.orphans, required this.totalNodes});

  bool get hasOrphans => orphans.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'orphans': orphans.map((n) => n.toJson()).toList(),
        'totalNodes': totalNodes,
        'orphanCount': orphans.length,
      };
}

/// A detected circular dependency: an ordered list of node ids that form a
/// cycle.
class DependencyCycle {
  final List<String> nodeIds;

  const DependencyCycle(this.nodeIds);

  String get render => '${nodeIds.join(' → ')} → ${nodeIds.first}';

  Map<String, dynamic> toJson() => {'cycle': nodeIds, 'render': render};
}
