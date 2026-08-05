class ParsedDocument {
  final String fileName;
  final String extension;
  final String rawText;
  final int characterCount;

  ParsedDocument({
    required this.fileName,
    required this.extension,
    required this.rawText,
    required this.characterCount,
  });
}

class DocumentParserEngine {
  ParsedDocument parseTextContent(String fileName, String content) {
    final ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : 'txt';
    return ParsedDocument(
      fileName: fileName,
      extension: ext,
      rawText: content,
      characterCount: content.length,
    );
  }
}
