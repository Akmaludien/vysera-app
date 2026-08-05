import '../models/memory_entry.dart';
import '../models/memory_type.dart';
import '../retrievers/memory_retriever.dart';

class RetrieveMemoryUseCase {
  final MemoryRetriever retriever;

  RetrieveMemoryUseCase(this.retriever);

  Future<List<MemoryEntry>> execute({
    required String query,
    String? activeSpaceId,
    MemoryType? typeFilter,
    int topK = 5,
  }) {
    return retriever.retrieveRelevantMemories(
      query: query,
      activeSpaceId: activeSpaceId,
      typeFilter: typeFilter,
      topK: topK,
    );
  }
}
