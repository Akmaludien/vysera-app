import '../models/mcp_resource.dart';
import '../server/mcp_session_manager.dart';

/// Reads a resource from a connected MCP server by URI.
class ReadMcpResourceUseCase {
  final McpSessionManager sessionManager;

  ReadMcpResourceUseCase(this.sessionManager);

  Future<McpResourceResult> execute(String serverId, String uri) async {
    if (!sessionManager.isConnected(serverId)) {
      await sessionManager.connect(serverId);
    }
    final client = sessionManager.clientFor(serverId);
    return client.readResource(uri);
  }
}
