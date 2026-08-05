import '../models/knowledge_node.dart';
import '../models/knowledge_node_type.dart';
import '../service/knowledge_graph_service.dart';

/// Performs semantic (keyword) search over the knowledge graph.
class QueryKnowledgeGraphUseCase {
  final KnowledgeGraphService service;

  QueryKnowledgeGraphUseCase(this.service);

  List<KnowledgeNode> execute(
    String query, {
    KnowledgeNodeType? type,
    int limit = 20,
    double minimumScore = 0.0,
  }) {
    return service.search(
      query,
      type: type,
      limit: limit,
      minimumScore: minimumScore,
    );
  }
}
