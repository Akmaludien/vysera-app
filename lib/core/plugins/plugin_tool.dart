/// A callable tool exposed by a runtime plugin.
///
/// This is the foundational tool contract of the Plugin Runtime. It is
/// intentionally decoupled from the Hermes tool interface
/// (`lib/core/hermes/tools/hermes_tool_interface.dart`) so the runtime can
/// exist standalone; the future Hermes Tool Provider adapter will map these
/// into Hermes tools.
class PluginTool {
  /// Tool name (unique within a plugin; namespaced `pluginId.toolName` at the
  /// runtime level).
  final String name;

  /// Human readable description.
  final String description;

  /// JSON-schema-ish parameter specification (name → type/constraints).
  final Map<String, dynamic> parameters;

  /// Whether the tool mutates state (write) or is read-only.
  final bool mutates;

  /// The execution function. Returns a JSON-serializable value.
  final Future<dynamic> Function(Map<String, dynamic> args) execute;

  const PluginTool({
    required this.name,
    required this.description,
    this.parameters = const {},
    this.mutates = false,
    required this.execute,
  });
}
