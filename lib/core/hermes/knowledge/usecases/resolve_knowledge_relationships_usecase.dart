import '../models/knowledge_node.dart';
import '../models/knowledge_relationship.dart';
import '../service/knowledge_graph_service.dart';

/// Runs relationship inference over the graph (or a single node), returning
/// the newly inferred relationships. Use after building or after incremental
/// data changes.
class ResolveKnowledgeRelationshipsUseCase {
  final KnowledgeGraphService service;

  ResolveKnowledgeRelationshipsUseCase(this.service);

  List<KnowledgeRelationship> execute({String? nodeId}) {
    if (nodeId != null) {
      return service.resolveRelationshipsFor(nodeId);
    }
    return service.resolveRelationships();
  }

  /// Convenience: all nodes related to [nodeId] through any relationship.
  List<KnowledgeNode> neighbors(String nodeId) =>
      service.graph.neighborsOf(nodeId);
}
