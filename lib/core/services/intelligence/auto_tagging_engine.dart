class AutoTaggingEngine {
  /// Extract auto-tags based on keyword matching
  List<String> extractTags(String content) {
    final lower = content.toLowerCase();
    final Set<String> tags = {};

    if (lower.contains('flutter') || lower.contains('dart')) tags.add('flutter');
    if (lower.contains('ai') || lower.contains('llm') || lower.contains('prompt')) tags.add('ai');
    if (lower.contains('meeting') || lower.contains('agenda')) tags.add('meeting');
    if (lower.contains('design') || lower.contains('ui') || lower.contains('ux')) tags.add('design');
    if (lower.contains('task') || lower.contains('todo') || lower.contains('deadline')) tags.add('tasks');

    return tags.toList();
  }
}
