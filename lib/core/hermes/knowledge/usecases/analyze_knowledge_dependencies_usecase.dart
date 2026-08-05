import '../models/knowledge_dependency.dart';
import '../service/knowledge_graph_service.dart';

/// Analyzes dependencies for a single node: what it depends on and what
/// depends on it.
class AnalyzeKnowledgeDependenciesUseCase {
  final KnowledgeGraphService service;

  AnalyzeKnowledgeDependenciesUseCase(this.service);

  DependencyInfo execute(String nodeId) => service.dependencies(nodeId);
}
