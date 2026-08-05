import '../models/knowledge_dependency.dart';
import '../service/knowledge_graph_service.dart';

/// Detects orphaned nodes (no incoming relationships) and dependency cycles.
class DetectKnowledgeOrphansUseCase {
  final KnowledgeGraphService service;

  DetectKnowledgeOrphansUseCase(this.service);

  OrphanReport orphans() => service.orphans();

  List<DependencyCycle> cycles() => service.cycles();
}
