import 'document_parser_engine.dart';

class FileAttachmentAIService {
  String generateSummarizationPrompt(ParsedDocument doc) {
    return 'Summarize the following document titled "${doc.fileName}":\n\n${doc.rawText}';
  }

  List<String> chunkContent(ParsedDocument doc, {int chunkSize = 500}) {
    if (doc.rawText.length <= chunkSize) return [doc.rawText];
    final List<String> chunks = [];
    for (int i = 0; i < doc.rawText.length; i += chunkSize) {
      final end = (i + chunkSize < doc.rawText.length) ? i + chunkSize : doc.rawText.length;
      chunks.add(doc.rawText.substring(i, end));
    }
    return chunks;
  }
}
