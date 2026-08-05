import '../models/memory_entry.dart';
import '../models/memory_type.dart';
import '../stores/memory_store.dart';
import '../rankers/memory_ranker.dart';

class MemoryRetriever {
  final MemoryStore store;
  final MemoryRanker ranker;

  MemoryRetriever({
    required this.store,
    required this.ranker,
  });

  Future<List<MemoryEntry>> retrieveRelevantMemories({
    required String query,
    String? activeSpaceId,
    MemoryType? typeFilter,
    int topK = 5,
  }) async {
    final candidates = await store.search(query: query, type: typeFilter, limit: 30);
    final ranked = ranker.rankMemories(
      memories: candidates,
      query: query,
      activeSpaceId: activeSpaceId,
    );
    return ranked.take(topK).toList();
  }
}
