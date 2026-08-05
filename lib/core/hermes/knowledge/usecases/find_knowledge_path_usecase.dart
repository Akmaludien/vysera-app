import '../models/knowledge_path.dart';
import '../models/knowledge_relationship_type.dart';
import '../service/knowledge_graph_service.dart';

/// Finds the shortest path (fewest hops) between two graph nodes.
class FindKnowledgePathUseCase {
  final KnowledgeGraphService service;

  FindKnowledgePathUseCase(this.service);

  KnowledgePath execute(
    String startId,
    String endId, {
    List<KnowledgeRelationshipType> relationshipTypes = const [],
    bool best = false,
  }) {
    if (best) {
      return service.bestPath(
        startId,
        endId,
        relationshipTypes: relationshipTypes,
      );
    }
    return service.shortestPath(
      startId,
      endId,
      relationshipTypes: relationshipTypes,
    );
  }
}
