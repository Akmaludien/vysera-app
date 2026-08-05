import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/services/knowledge/obsidian_markdown_parser.dart';
import 'package:vysera/core/services/knowledge/backlink_indexer_service.dart';

void main() {
  group('Phase 146-155 Personal Knowledge Engine & Knowledge Graph Tests', () {
    late ObsidianMarkdownParser parser;
    late BacklinkIndexerService indexer;

    setUp(() {
      parser = ObsidianMarkdownParser();
      indexer = BacklinkIndexerService(parser);
    });

    test('ObsidianMarkdownParser extracts [[WikiLinks]] and aliases correctly', () {
      const text = 'Check out [[Architecture Plan]] and [[Riverpod State|Riverpod]] for details.';
      final links = parser.extractWikiLinks(text);

      expect(links.length, equals(2));
      expect(links.contains('Architecture Plan'), equals(true));
      expect(links.contains('Riverpod State'), equals(true));
    });

    test('BacklinkIndexerService builds bi-directional node connections', () {
      indexer.indexNote(
        'System Architecture',
        'References [[Database Encryption]] and [[AI Subagent Coordinator]].',
      );

      expect(indexer.nodeCount, equals(3));
      final mainNode = indexer.getNode('System Architecture');
      expect(mainNode?.outgoingLinks.contains('Database Encryption'), equals(true));

      final targetNode = indexer.getNode('Database Encryption');
      expect(targetNode?.incomingLinks.contains('System Architecture'), equals(true));
    });
  });
}
