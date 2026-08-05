/// The kinds of entities that can appear as nodes in the Hermes Knowledge Graph.
///
/// Each [KnowledgeNodeType] maps to a domain entity family backed by the
/// existing Isar repositories. The graph never stores a second copy of the
/// data — nodes reference entity ids (`entityId`) and the graph builder loads
/// entities on demand from the repositories (no duplicate storage).
enum KnowledgeNodeType {
  space('Space'),
  task('Task'),
  note('Note'),
  file('File'),
  calendar('Calendar Event'),
  conversation('Conversation'),
  activity('Activity'),
  memory('Memory'),
  plugin('Plugin');

  /// Human readable label used in rendering and reports.
  final String label;

  const KnowledgeNodeType(this.label);

  static KnowledgeNodeType? fromName(String name) {
    for (final type in KnowledgeNodeType.values) {
      if (type.name == name) return type;
    }
    return null;
  }
}
