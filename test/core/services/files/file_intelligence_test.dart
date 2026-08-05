import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/services/files/document_parser_engine.dart';
import 'package:vysera/core/services/files/file_attachment_ai_service.dart';

void main() {
  group('Phase 126-135 File Intelligence & Attachment AI Engine Tests', () {
    late DocumentParserEngine parser;
    late FileAttachmentAIService aiService;

    setUp(() {
      parser = DocumentParserEngine();
      aiService = FileAttachmentAIService();
    });

    test('DocumentParserEngine extracts text content and extension', () {
      const fileName = 'architecture_blueprint.md';
      const content = '# Architecture Blueprint\nClean architecture with Riverpod.';

      final parsed = parser.parseTextContent(fileName, content);
      expect(parsed.fileName, equals(fileName));
      expect(parsed.extension, equals('md'));
      expect(parsed.characterCount, equals(content.length));
    });

    test('FileAttachmentAIService generates prompt and chunks long content', () {
      const fileName = 'notes.txt';
      final longContent = List.generate(20, (i) => 'Line $i of important notes content.').join('\n');

      final parsed = parser.parseTextContent(fileName, longContent);
      final prompt = aiService.generateSummarizationPrompt(parsed);
      expect(prompt.contains(fileName), equals(true));

      final chunks = aiService.chunkContent(parsed, chunkSize: 100);
      expect(chunks.length > 1, equals(true));
    });
  });
}
