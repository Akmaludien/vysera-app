/// The transport type used to reach an MCP server.
enum McpTransportType {
  /// JSON-RPC over stdio (child process stdin/stdout).
  stdio,

  /// JSON-RPC over HTTP(S) (Streamable HTTP transport, JSON-RPC payloads).
  http,
}

/// Declarative definition of an MCP server that Hermes can connect to.
///
/// This is the client-side registration record: it describes *how* to reach
/// the server. No server is implemented yet — only the reusable client
/// framework. Registering a definition does not connect to anything.
class McpServerDefinition {
  /// Stable unique id (e.g. `github-mcp`, `filesystem-mcp`).
  final String id;

  /// Human-readable name.
  final String name;

  /// Short description.
  final String description;

  /// Transport type (stdio or http).
  final McpTransportType transportType;

  /// For stdio: the executable to spawn.
  final String? command;

  /// For stdio: command-line arguments.
  final List<String> args;

  /// For stdio: environment variables (name → value).
  final Map<String, String> env;

  /// For http: base URL (e.g. `https://example.com/mcp`).
  final String? url;

  /// Optional HTTP headers (e.g. Authorization).
  final Map<String, String> headers;

  /// Whether this server is enabled (defaults to true).
  final bool enabled;

  /// Client name advertised during the initialize handshake.
  final String clientName;

  /// Client version advertised during the initialize handshake.
  final String clientVersion;

  /// MCP protocol version requested during initialize.
  final String protocolVersion;

  const McpServerDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.transportType,
    this.command,
    this.args = const [],
    this.env = const {},
    this.url,
    this.headers = const {},
    this.enabled = true,
    this.clientName = 'vysera-hermes',
    this.clientVersion = '1.0.0',
    this.protocolVersion = '2025-03-26',
  });

  McpServerDefinition copyWith({
    String? id,
    String? name,
    String? description,
    McpTransportType? transportType,
    String? command,
    List<String>? args,
    Map<String, String>? env,
    String? url,
    Map<String, String>? headers,
    bool? enabled,
    String? clientName,
    String? clientVersion,
    String? protocolVersion,
  }) {
    return McpServerDefinition(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      transportType: transportType ?? this.transportType,
      command: command ?? this.command,
      args: args ?? this.args,
      env: env ?? this.env,
      url: url ?? this.url,
      headers: headers ?? this.headers,
      enabled: enabled ?? this.enabled,
      clientName: clientName ?? this.clientName,
      clientVersion: clientVersion ?? this.clientVersion,
      protocolVersion: protocolVersion ?? this.protocolVersion,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'transportType': transportType.name,
        'command': command,
        'args': args,
        'env': env,
        'url': url,
        'headers': headers,
        'enabled': enabled,
        'clientName': clientName,
        'clientVersion': clientVersion,
        'protocolVersion': protocolVersion,
      }..removeWhere((_, v) => v == null);

  factory McpServerDefinition.fromJson(Map<String, dynamic> json) {
    return McpServerDefinition(
      id: json['id'] as String,
      name: json['name'] as String? ?? json['id'] as String,
      description: json['description'] as String? ?? '',
      transportType: McpTransportType.values.firstWhere(
        (t) => t.name == json['transportType'],
        orElse: () => McpTransportType.stdio,
      ),
      command: json['command'] as String?,
      args: (json['args'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      env: (json['env'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, v.toString())),
      url: json['url'] as String?,
      headers: (json['headers'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, v.toString())),
      enabled: json['enabled'] as bool? ?? true,
      clientName: json['clientName'] as String? ?? 'vysera-hermes',
      clientVersion: json['clientVersion'] as String? ?? '1.0.0',
      protocolVersion: json['protocolVersion'] as String? ?? '2025-03-26',
    );
  }
}

/// Convenience factory for a stdio server definition.
McpServerDefinition stdioServer({
  required String id,
  required String name,
  required String command,
  List<String> args = const [],
  Map<String, String> env = const {},
  String description = '',
}) {
  return McpServerDefinition(
    id: id,
    name: name,
    description: description,
    transportType: McpTransportType.stdio,
    command: command,
    args: args,
    env: env,
  );
}

/// Convenience factory for an HTTP server definition.
McpServerDefinition httpServer({
  required String id,
  required String name,
  required String url,
  Map<String, String> headers = const {},
  String description = '',
}) {
  return McpServerDefinition(
    id: id,
    name: name,
    description: description,
    transportType: McpTransportType.http,
    url: url,
    headers: headers,
  );
}
