import 'mcp_capabilities.dart';
import 'mcp_server_definition.dart';

/// Lifecycle state of an MCP client session.
enum McpSessionState {
  /// Definition registered but no connection attempted.
  idle,

  /// Connecting (transport opening, initialize handshake in progress).
  connecting,

  /// Connected and initialized (capabilities discovered).
  connected,

  /// Connection lost or explicitly closed.
  disconnected,

  /// A fatal error occurred; the session must be recreated.
  failed,
}

/// Tracks a single client↔server session.
///
/// A session wraps the transport, the negotiated protocol version, the
/// server's advertised capabilities, and the client identity. Sessions are
/// created and owned by [McpSessionManager].
class McpSession {
  /// Server definition this session belongs to.
  final McpServerDefinition definition;

  /// Current lifecycle state.
  McpSessionState state;

  /// Protocol version negotiated during initialize.
  String? protocolVersion;

  /// Server's advertised capabilities (null until initialized).
  McpServerCapabilities? capabilities;

  /// Server's self-reported name/version (from initialize result).
  String? serverName;

  String? serverVersion;

  /// Session start time.
  final DateTime createdAt;

  /// Last activity time (updated on each request/response).
  DateTime lastActivityAt;

  /// Optional session id for HTTP transports (from initialize result).
  String? sessionId;

  McpSession({
    required this.definition,
    this.state = McpSessionState.idle,
    this.protocolVersion,
    this.capabilities,
    this.serverName,
    this.serverVersion,
    DateTime? createdAt,
    DateTime? lastActivityAt,
    this.sessionId,
  })  : createdAt = createdAt ?? DateTime.now(),
        lastActivityAt = lastActivityAt ?? DateTime.now();

  bool get isConnected => state == McpSessionState.connected;

  Map<String, dynamic> toJson() => {
        'serverId': definition.id,
        'state': state.name,
        'protocolVersion': protocolVersion,
        'serverName': serverName,
        'serverVersion': serverVersion,
        'capabilities': capabilities?.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'lastActivityAt': lastActivityAt.toIso8601String(),
        'sessionId': sessionId,
      }..removeWhere((_, v) => v == null);
}
