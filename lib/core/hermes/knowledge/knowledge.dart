/// Hermes Knowledge Graph Engine (Phase 36).
///
/// Barrel export for the knowledge graph subsystem: models, graph builder,
/// query engine, relationship resolver, dependency analyzer, service,
/// providers and use cases.
library;

export 'models/knowledge_dependency.dart';
export 'models/knowledge_exception.dart';
export 'models/knowledge_graph.dart';
export 'models/knowledge_node.dart';
export 'models/knowledge_node_type.dart';
export 'models/knowledge_path.dart';
export 'models/knowledge_relationship.dart';
export 'models/knowledge_relationship_type.dart';
export 'graph_builder/knowledge_graph_builder.dart';
export 'query/knowledge_query_engine.dart';
export 'resolver/relationship_resolver.dart';
export 'analyzer/dependency_analyzer.dart';
export 'service/knowledge_graph_service.dart';
export 'providers/knowledge_graph_providers.dart';
export 'usecases/analyze_knowledge_dependencies_usecase.dart';
export 'usecases/build_knowledge_graph_usecase.dart';
export 'usecases/detect_knowledge_orphans_usecase.dart';
export 'usecases/find_knowledge_path_usecase.dart';
export 'usecases/query_knowledge_graph_usecase.dart';
export 'usecases/resolve_knowledge_relationships_usecase.dart';
