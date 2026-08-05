import '../models/mcp_resource.dart';
import '../server/mcp_session_manager.dart';

/// Retrieves a prompt template from a connected MCP server.
class GetMcpPromptUseCase {
  final McpSessionManager sessionManager;

  GetMcpPromptUseCase(this.sessionManager);

  Future<McpResourceResult> execute(
    String serverId,
    String promptName, {
    Map<String, dynamic> arguments = const {},
  }) async {
    if (!sessionManager.isConnected(serverId)) {
      await sessionManager.connect(serverId);
    }
    final client = sessionManager.clientFor(serverId);
    return client.getPrompt(promptName, arguments: arguments);
  }
}
