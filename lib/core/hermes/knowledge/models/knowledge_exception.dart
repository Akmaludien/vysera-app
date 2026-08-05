/// Base exception for the knowledge graph subsystem.
class KnowledgeGraphException implements Exception {
  final String message;
  const KnowledgeGraphException(this.message);

  @override
  String toString() => 'KnowledgeGraphException: $message';
}

/// Thrown when a node id cannot be resolved in the graph.
class KnowledgeNodeNotFoundException extends KnowledgeGraphException {
  const KnowledgeNodeNotFoundException(String nodeId)
      : super('Knowledge graph node not found: $nodeId');
}

/// Thrown when the graph has not been built yet.
class KnowledgeGraphNotBuiltException extends KnowledgeGraphException {
  const KnowledgeGraphNotBuiltException()
      : super('Knowledge graph has not been built. Call build() first.');
}
