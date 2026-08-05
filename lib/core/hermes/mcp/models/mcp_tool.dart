/// A tool exposed by an MCP server (`tools/list`).
///
/// [inputSchema] is a JSON Schema object describing the tool arguments. The
/// client bridges this into a HermesTool so MCP tools become Hermes plugins.
class McpTool {
  /// Tool name (unique within the server).
  final String name;

  /// Human-readable description.
  final String description;

  /// JSON Schema describing accepted arguments.
  final Map<String, dynamic> inputSchema;

  const McpTool({
    required this.name,
    required this.description,
    this.inputSchema = const {},
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'inputSchema': inputSchema,
      };

  factory McpTool.fromJson(Map<String, dynamic> json) {
    return McpTool(
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      inputSchema: json['inputSchema'] as Map<String, dynamic>? ?? const {},
    );
  }
}
