import '../analyzer/dependency_analyzer.dart';
import '../graph_builder/knowledge_graph_builder.dart';
import '../models/knowledge_dependency.dart';
import '../models/knowledge_exception.dart';
import '../models/knowledge_graph.dart';
import '../models/knowledge_node.dart';
import '../models/knowledge_node_type.dart';
import '../models/knowledge_path.dart';
import '../models/knowledge_relationship.dart';
import '../models/knowledge_relationship_type.dart';
import '../query/knowledge_query_engine.dart';
import '../resolver/relationship_resolver.dart';

/// Facade over the knowledge graph subsystem.
///
/// Owns the lifecycle: build → resolve (inference) → query/analyze. All
/// higher layers (providers, use cases, Hermes engine) depend on this facade,
/// never on the internal engine/analyzer/resolver directly.
class KnowledgeGraphService {
  final KnowledgeGraphBuilder _builder;
  KnowledgeGraph? _graph;
  KnowledgeQueryEngine? _queryEngine;
  DependencyAnalyzer? _analyzer;
  RelationshipResolver? _resolver;
  bool _resolved = false;

  KnowledgeGraphService(this._builder);

  /// Whether the graph has been built.
  bool get isBuilt => _graph != null;

  /// Whether relationship inference has been applied.
  bool get isResolved => _resolved;

  KnowledgeGraph get graph {
    final g = _graph;
    if (g == null) throw const KnowledgeGraphNotBuiltException();
    return g;
  }

  KnowledgeQueryEngine get queryEngine {
    final q = _queryEngine;
    if (q == null) throw const KnowledgeGraphNotBuiltException();
    return q;
  }

  DependencyAnalyzer get analyzer {
    final a = _analyzer;
    if (a == null) throw const KnowledgeGraphNotBuiltException();
    return a;
  }

  /// Builds the graph and runs relationship inference.
  Future<KnowledgeGraph> build({bool inferRelationships = true}) async {
    final graph = await _builder.build();
    _graph = graph;
    _queryEngine = KnowledgeQueryEngine(graph);
    _analyzer = DependencyAnalyzer(graph);
    _resolver = RelationshipResolver(graph);
    _resolved = false;
    if (inferRelationships) {
      _resolver!.inferAll();
      _resolved = true;
    }
    return graph;
  }

  /// Re-runs relationship inference (e.g. after incremental updates).
  List<KnowledgeRelationship> resolveRelationships() {
    final resolver = _resolver;
    if (resolver == null) throw const KnowledgeGraphNotBuiltException();
    final added = resolver.inferAll();
    _resolved = true;
    return added;
  }

  /// Runs relationship inference for a single node.
  List<KnowledgeRelationship> resolveRelationshipsFor(String nodeId) {
    final resolver = _resolver;
    if (resolver == null) throw const KnowledgeGraphNotBuiltException();
    return resolver.inferFor(nodeId);
  }

  // --- Query API (delegates to engine) ---

  KnowledgeNode getNode(String id) => queryEngine.getNode(id);

  List<KnowledgeNode> search(
    String query, {
    KnowledgeNodeType? type,
    int limit = 20,
    double minimumScore = 0.0,
  }) =>
      queryEngine.semanticSearch(
        query,
        type: type,
        limit: limit,
        minimumScore: minimumScore,
      );

  List<TraversalStep> traverse(
    String startId, {
    bool depthFirst = false,
    int maxDepth = -1,
    List<KnowledgeRelationshipType> relationshipTypes = const [],
  }) =>
      depthFirst
          ? queryEngine.dfs(
              startId,
              maxDepth: maxDepth,
              relationshipTypes: relationshipTypes,
            )
          : queryEngine.bfs(
              startId,
              maxDepth: maxDepth,
              relationshipTypes: relationshipTypes,
            );

  KnowledgePath shortestPath(
    String startId,
    String endId, {
    List<KnowledgeRelationshipType> relationshipTypes = const [],
  }) =>
      queryEngine.shortestPath(startId, endId, relationshipTypes: relationshipTypes);

  KnowledgePath bestPath(
    String startId,
    String endId, {
    List<KnowledgeRelationshipType> relationshipTypes = const [],
  }) =>
      queryEngine.bestPath(startId, endId, relationshipTypes: relationshipTypes);

  // --- Analysis API (delegates to analyzer) ---

  DependencyInfo dependencies(String nodeId) => analyzer.analyze(nodeId);

  OrphanReport orphans() => analyzer.detectOrphans();

  List<DependencyCycle> cycles() => analyzer.detectCycles();

  Map<String, List<String>> dependencyMap() => analyzer.dependencyMap();

  List<KnowledgeNode> transitiveDependencies(String nodeId) =>
      analyzer.transitiveDependencies(nodeId);

  // --- Introspection ---

  List<KnowledgeNode> nodesOfType(KnowledgeNodeType type) =>
      graph.nodesOfType(type);

  List<KnowledgeRelationship> relationshipsOfType(
    KnowledgeRelationshipType type,
  ) =>
      graph.relationshipsOfType(type);

  /// Renders a compact, LLM-friendly summary of the graph for inclusion in the
  /// Hermes system prompt (the "graph context" stage of the request pipeline).
  String renderContext({int maxNodes = 40, int maxEdges = 80}) {
    final g = graph;
    final buffer = StringBuffer();
    buffer.writeln('=== HERMES KNOWLEDGE GRAPH CONTEXT ===');
    buffer.writeln('Nodes: ${g.nodeCount} · Edges: ${g.edgeCount}');

    final byType = <KnowledgeNodeType, int>{};
    for (final node in g.nodes) {
      byType[node.type] = (byType[node.type] ?? 0) + 1;
    }
    final typeSummary = byType.entries
        .map((e) => '${e.key.name}:${e.value}')
        .join(' · ');
    buffer.writeln('Composition: $typeSummary');

    if (g.nodeCount <= maxNodes) {
      buffer.writeln('--- Nodes ---');
      for (final node in g.nodes.take(maxNodes)) {
        buffer.writeln(
          '• [${node.type.name}] ${node.label}'
          '${node.spaceId != null ? ' (space:${node.spaceId})' : ''}'
          '${node.summary != null && node.summary!.isNotEmpty ? ' — ${node.summary}' : ''}',
        );
      }
    } else {
      // Sample representative nodes per type.
      buffer.writeln('--- Nodes (sampled) ---');
      for (final type in KnowledgeNodeType.values) {
        final samples = g.nodesOfType(type).take(5);
        for (final node in samples) {
          buffer.writeln('• [${type.name}] ${node.label}');
        }
      }
    }

    buffer.writeln('--- Key Relationships (sample) ---');
    var count = 0;
    for (final rel in g.relationships) {
      if (count >= maxEdges) break;
      final source = g.getNode(rel.sourceId)?.label ?? rel.sourceId;
      final target = g.getNode(rel.targetId)?.label ?? rel.targetId;
      buffer.writeln('• $source --${rel.type.name}--> $target'
          '${rel.provenance == 'inferred' ? ' (inferred)' : ''}');
      count++;
    }

    buffer.writeln('==========================================');
    return buffer.toString();
  }

  Map<String, dynamic> toJson() => graph.toJson();
}
