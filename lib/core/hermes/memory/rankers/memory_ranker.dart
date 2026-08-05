import '../models/memory_entry.dart';

class MemoryRanker {
  double calculateScore({
    required MemoryEntry entry,
    String? currentQuery,
    String? activeSpaceId,
  }) {
    final now = DateTime.now();

    // 1. Importance (0.0 - 1.0) -> Weight: 0.30
    final importanceScore = entry.importanceScore;

    // 2. Recency (Decay formula over days) -> Weight: 0.25
    final daysOld = now.difference(entry.updatedAt).inHours / 24.0;
    final recencyScore = 1.0 / (1.0 + (daysOld / 7.0)); // Half-life of 7 days

    // 3. Frequency (Access count) -> Weight: 0.15
    final frequencyScore = (entry.accessCount / (entry.accessCount + 5.0));

    // 4. Workspace Relevance -> Weight: 0.15
    double workspaceRelevance = 0.5;
    if (activeSpaceId != null && activeSpaceId.isNotEmpty) {
      if (entry.metadata['spaceId'] == activeSpaceId) {
        workspaceRelevance = 1.0;
      }
    }

    // 5. Query Keyword Match -> Weight: 0.15
    double queryRelevance = 0.5;
    if (currentQuery != null && currentQuery.trim().isNotEmpty) {
      final q = currentQuery.toLowerCase();
      if (entry.title.toLowerCase().contains(q) || entry.content.toLowerCase().contains(q)) {
        queryRelevance = 1.0;
      }
    }

    final finalScore = (importanceScore * 0.30) +
        (recencyScore * 0.25) +
        (frequencyScore * 0.15) +
        (workspaceRelevance * 0.15) +
        (queryRelevance * 0.15);

    return double.parse(finalScore.toStringAsFixed(4));
  }

  List<MemoryEntry> rankMemories({
    required List<MemoryEntry> memories,
    String? query,
    String? activeSpaceId,
  }) {
    final scored = memories.map((m) {
      final score = calculateScore(
        entry: m,
        currentQuery: query,
        activeSpaceId: activeSpaceId,
      );
      return MapEntry(m, score);
    }).toList();

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }
}
