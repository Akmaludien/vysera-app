import '../models/mcp_resource.dart';
import '../server/mcp_session_manager.dart';

/// Invokes a tool on a connected MCP server.
class CallMcpToolUseCase {
  final McpSessionManager sessionManager;

  CallMcpToolUseCase(this.sessionManager);

  Future<McpResourceResult> execute(
    String serverId,
    String toolName, {
    Map<String, dynamic> arguments = const {},
  }) async {
    if (!sessionManager.isConnected(serverId)) {
      await sessionManager.connect(serverId);
    }
    final client = sessionManager.clientFor(serverId);
    return client.callTool(toolName, arguments: arguments);
  }
}
