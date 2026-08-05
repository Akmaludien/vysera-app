import '../models/knowledge_graph.dart';
import '../service/knowledge_graph_service.dart';

/// Builds (or rebuilds) the in-memory knowledge graph from repositories and
/// runs relationship inference. Returns the built graph.
class BuildKnowledgeGraphUseCase {
  final KnowledgeGraphService service;

  BuildKnowledgeGraphUseCase(this.service);

  Future<KnowledgeGraph> execute({bool inferRelationships = true}) {
    return service.build(inferRelationships: inferRelationships);
  }
}
