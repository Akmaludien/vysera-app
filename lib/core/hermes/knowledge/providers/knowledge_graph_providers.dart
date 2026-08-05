import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/today/providers/today_dashboard_providers.dart';
import '../../memory/providers/hermes_memory_providers.dart';
import '../../plugins/providers/plugin_providers.dart';
import '../analyzer/dependency_analyzer.dart';
import '../graph_builder/knowledge_graph_builder.dart';
import '../models/knowledge_graph.dart';
import '../query/knowledge_query_engine.dart';
import '../service/knowledge_graph_service.dart';
import '../usecases/analyze_knowledge_dependencies_usecase.dart';
import '../usecases/build_knowledge_graph_usecase.dart';
import '../usecases/detect_knowledge_orphans_usecase.dart';
import '../usecases/find_knowledge_path_usecase.dart';
import '../usecases/query_knowledge_graph_usecase.dart';
import '../usecases/resolve_knowledge_relationships_usecase.dart';

/// Builds the knowledge graph from all existing Isar repositories, the Hermes
/// memory store, and the plugin registry (no duplicate storage).
final knowledgeGraphBuilderProvider = Provider<KnowledgeGraphBuilder>((ref) {
  return KnowledgeGraphBuilder(
    spaceRepo: ref.watch(spaceRepoProvider),
    taskRepo: ref.watch(taskRepoProvider),
    noteRepo: ref.watch(noteRepoProvider),
    fileRepo: ref.watch(fileRepoProvider),
    calendarRepo: ref.watch(calendarRepoProvider),
    conversationRepo: ref.watch(conversationRepoProvider),
    activityRepo: ref.watch(activityRepoProvider),
    memoryStore: ref.watch(memoryStoreProvider),
    pluginRegistry: ref.watch(pluginRegistryProvider),
  );
});

/// Facade over the knowledge graph subsystem. Lazily built; call
/// [KnowledgeGraphService.build] (via the build use case) before querying.
final knowledgeGraphServiceProvider = Provider<KnowledgeGraphService>((ref) {
  return KnowledgeGraphService(ref.watch(knowledgeGraphBuilderProvider));
});

/// The built in-memory graph (null until built).
final knowledgeGraphProvider = Provider<KnowledgeGraph?>((ref) {
  final service = ref.watch(knowledgeGraphServiceProvider);
  return service.isBuilt ? service.graph : null;
});

/// Current query engine (null until built).
final knowledgeQueryEngineProvider = Provider<KnowledgeQueryEngine?>((ref) {
  final service = ref.watch(knowledgeGraphServiceProvider);
  return service.isBuilt ? service.queryEngine : null;
});

/// Current dependency analyzer (null until built).
final knowledgeDependencyAnalyzerProvider = Provider<DependencyAnalyzer?>((ref) {
  final service = ref.watch(knowledgeGraphServiceProvider);
  return service.isBuilt ? service.analyzer : null;
});

// --- Use case providers ---
final buildKnowledgeGraphUseCaseProvider = Provider<BuildKnowledgeGraphUseCase>((ref) {
  return BuildKnowledgeGraphUseCase(ref.watch(knowledgeGraphServiceProvider));
});

final queryKnowledgeGraphUseCaseProvider = Provider<QueryKnowledgeGraphUseCase>((ref) {
  return QueryKnowledgeGraphUseCase(ref.watch(knowledgeGraphServiceProvider));
});

final findKnowledgePathUseCaseProvider = Provider<FindKnowledgePathUseCase>((ref) {
  return FindKnowledgePathUseCase(ref.watch(knowledgeGraphServiceProvider));
});

final analyzeKnowledgeDependenciesUseCaseProvider =
    Provider<AnalyzeKnowledgeDependenciesUseCase>((ref) {
  return AnalyzeKnowledgeDependenciesUseCase(ref.watch(knowledgeGraphServiceProvider));
});

final detectKnowledgeOrphansUseCaseProvider =
    Provider<DetectKnowledgeOrphansUseCase>((ref) {
  return DetectKnowledgeOrphansUseCase(ref.watch(knowledgeGraphServiceProvider));
});

final resolveKnowledgeRelationshipsUseCaseProvider =
    Provider<ResolveKnowledgeRelationshipsUseCase>((ref) {
  return ResolveKnowledgeRelationshipsUseCase(
    ref.watch(knowledgeGraphServiceProvider),
  );
});

/// Async provider that builds the graph once and exposes it. Consumers that
/// need the graph simply watch this provider.
final builtKnowledgeGraphProvider = FutureProvider<KnowledgeGraph>((ref) async {
  final useCase = ref.watch(buildKnowledgeGraphUseCaseProvider);
  return useCase.execute();
});
