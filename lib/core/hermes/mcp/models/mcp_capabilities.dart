/// Capabilities advertised by an MCP server during the initialize handshake.
///
/// Mirrors the official MCP `ServerCapabilities` structure: a server may
/// declare support for tools, prompts, resources, and logging.
class McpServerCapabilities {
  /// Whether the server exposes tools (`tools/list`, `tools/call`).
  final bool tools;

  /// Whether the server exposes prompts (`prompts/list`, `prompts/get`).
  final bool prompts;

  /// Whether the server exposes resources (`resources/list`,
  /// `resources/read`).
  final bool resources;

  /// Whether the server supports logging notifications.
  final bool logging;

  const McpServerCapabilities({
    this.tools = false,
    this.prompts = false,
    this.resources = false,
    this.logging = false,
  });

  bool get isEmpty => !tools && !prompts && !resources && !logging;

  Map<String, dynamic> toJson() => {
        'tools': {'listChanged': tools},
        'prompts': {'listChanged': prompts},
        'resources': {'subscribe': resources, 'listChanged': resources},
        'logging': logging ? {} : null,
      }..removeWhere((_, v) => v == null);

  factory McpServerCapabilities.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const McpServerCapabilities();
    final tools = json['tools'];
    final prompts = json['prompts'];
    final resources = json['resources'];
    final logging = json['logging'];
    return McpServerCapabilities(
      tools: tools is Map,
      prompts: prompts is Map,
      resources: resources is Map,
      logging: logging is Map,
    );
  }
}
