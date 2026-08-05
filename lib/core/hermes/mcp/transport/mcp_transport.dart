import '../models/mcp_message.dart';

/// Abstract transport for MCP JSON-RPC messages.
///
/// The MCP client depends on this interface, not on any concrete transport,
/// so stdio and HTTP transports are swappable (open/closed via dependency
/// injection). This mirrors the official MCP architecture: transport is a
/// modular boundary.
abstract class McpTransport {
  /// Opens the transport (spawns the process / prepares the HTTP client).
  Future<void> open();

  /// Sends a JSON-RPC message and returns the matching response.
  ///
  /// Notifications are fire-and-forget; the caller should pass a message with
  /// a null id and expect a null response.
  Future<McpMessage?> send(McpMessage message);

  /// Closes the transport, releasing any underlying resources.
  Future<void> close();

  /// Stream of unsolicited server notifications (e.g. `notifications/*`).
  Stream<McpMessage> get notifications;
}
