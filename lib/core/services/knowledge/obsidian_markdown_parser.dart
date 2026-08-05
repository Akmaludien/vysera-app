class ObsidianMarkdownParser {
  /// Extracts [[WikiLinks]] from Markdown text
  List<String> extractWikiLinks(String text) {
    final regExp = RegExp(r'\[\[(.*?)\]\]');
    final matches = regExp.allMatches(text);
    final List<String> links = [];

    for (final m in matches) {
      final raw = m.group(1);
      if (raw != null && raw.trim().isNotEmpty) {
        // Handle alias [[NoteTitle|Alias]]
        final title = raw.split('|').first.trim();
        links.add(title);
      }
    }

    return links;
  }
}
