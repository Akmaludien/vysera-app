import '../models/mcp_exception.dart';
import '../models/mcp_server_definition.dart';

/// Registry of MCP server definitions.
///
/// This is the client-side catalog: it stores *definitions* (how to reach a
/// server), not live connections. Registering a definition is declarative and
/// does not connect to anything — connection happens on demand through
/// [McpSessionManager].
class McpServerRegistry {
  final Map<String, McpServerDefinition> _definitions = {};

  /// All registered definitions, keyed by id.
  Map<String, McpServerDefinition> get definitions =>
      Map.unmodifiable(_definitions);

  /// Definitions in insertion order.
  List<McpServerDefinition> get all => _definitions.values.toList(growable: false);

  /// Enabled definitions only.
  List<McpServerDefinition> get enabled =>
      _definitions.values.where((d) => d.enabled).toList(growable: false);

  /// Registers a server definition. Throws when the id is already taken.
  void register(McpServerDefinition definition) {
    if (_definitions.containsKey(definition.id)) {
      throw McpServerAlreadyRegisteredException(definition.id);
    }
    _definitions[definition.id] = definition;
  }

  /// Removes a server definition. Returns true when it existed.
  bool unregister(String id) => _definitions.remove(id) != null;

  /// Looks up a definition by id, or null.
  McpServerDefinition? find(String id) => _definitions[id];

  /// Enables or disables a definition (toggling the `enabled` flag).
  void setEnabled(String id, bool enabled) {
    final definition = _definitions[id];
    if (definition == null) {
      throw McpServerNotFoundException(id);
    }
    _definitions[id] = definition.copyWith(enabled: enabled);
  }

  bool isEnabled(String id) => _definitions[id]?.enabled ?? false;

  bool contains(String id) => _definitions.containsKey(id);
}

/// Thrown when a server id is already registered.
class McpServerAlreadyRegisteredException extends McpException {
  const McpServerAlreadyRegisteredException(String id)
      : super('MCP server already registered: $id');
}

/// Thrown when a server id is not registered.
class McpServerNotFoundException extends McpException {
  const McpServerNotFoundException(String id)
      : super('MCP server not found: $id');
}
