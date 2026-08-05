import '../models/mcp_session.dart';
import '../server/mcp_session_manager.dart';

/// Connects to an MCP server, performing the initialize handshake.
class ConnectMcpServerUseCase {
  final McpSessionManager sessionManager;

  ConnectMcpServerUseCase(this.sessionManager);

  Future<McpSession> execute(String serverId) {
    return sessionManager.connect(serverId);
  }
}
