import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/services/intelligence/auto_tagging_engine.dart';
import 'package:vysera/core/services/intelligence/semantic_search_engine.dart';

void main() {
  group('Phase 101-115 Workspace Intelligence & Semantic Search Engine Tests', () {
    late AutoTaggingEngine tagger;
    late SemanticSearchEngine searchEngine;

    setUp(() {
      tagger = AutoTaggingEngine();
      searchEngine = SemanticSearchEngine();
    });

    test('AutoTaggingEngine extracts relevant keywords from content', () {
      const text = 'Designing Flutter UI and integrating AI prompt templates for daily tasks.';
      final tags = tagger.extractTags(text);

      expect(tags.contains('flutter'), equals(true));
      expect(tags.contains('ai'), equals(true));
      expect(tags.contains('design'), equals(true));
      expect(tags.contains('tasks'), equals(true));
    });

    test('SemanticSearchEngine indexes documents and performs similarity search', () {
      final doc1 = SemanticDocument(
        id: 'doc_1',
        title: 'Flutter Architecture Spec',
        content: 'Clean architecture implementation using Riverpod and M3 design tokens.',
        tags: ['flutter', 'architecture'],
      );

      final doc2 = SemanticDocument(
        id: 'doc_2',
        title: 'AI Multi Agent Spec',
        content: 'Multi-agent coordinator and IPC event bus engine for local plugins.',
        tags: ['ai', 'agents'],
      );

      searchEngine.indexDocument(doc1);
      searchEngine.indexDocument(doc2);
      expect(searchEngine.indexedCount, equals(2));

      final results = searchEngine.search('Flutter Riverpod');
      expect(results.isNotEmpty, equals(true));
      expect(results.first.document.id, equals('doc_1'));
    });
  });
}
