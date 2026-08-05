class SemanticDocument {
  final String id;
  final String title;
  final String content;
  final List<String> tags;

  SemanticDocument({
    required this.id,
    required this.title,
    required this.content,
    this.tags = const [],
  });
}

class SemanticSearchResult {
  final SemanticDocument document;
  final double score;

  SemanticSearchResult({
    required this.document,
    required this.score,
  });
}

class SemanticSearchEngine {
  final List<SemanticDocument> _index = [];

  void indexDocument(SemanticDocument doc) {
    _index.removeWhere((d) => d.id == doc.id);
    _index.add(doc);
  }

  List<SemanticSearchResult> search(String query, {double threshold = 0.1}) {
    if (query.trim().isEmpty) return [];

    final terms = query.toLowerCase().split(RegExp(r'\s+'));
    final List<SemanticSearchResult> results = [];

    for (final doc in _index) {
      double matchScore = 0.0;
      final textToMatch = '${doc.title} ${doc.content} ${doc.tags.join(" ")}'.toLowerCase();

      for (final term in terms) {
        if (textToMatch.contains(term)) {
          matchScore += 0.35;
        }
      }

      if (matchScore >= threshold) {
        results.add(SemanticSearchResult(document: doc, score: matchScore));
      }
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  int get indexedCount => _index.length;
}
