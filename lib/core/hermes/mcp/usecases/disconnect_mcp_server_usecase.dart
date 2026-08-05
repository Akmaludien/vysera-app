import '../server/mcp_session_manager.dart';

/// Disconnects an MCP session (closes the transport, releases resources).
class DisconnectMcpServerUseCase {
  final McpSessionManager sessionManager;

  DisconnectMcpServerUseCase(this.sessionManager);

  Future<void> execute(String serverId) {
    return sessionManager.disconnect(serverId);
  }
}
