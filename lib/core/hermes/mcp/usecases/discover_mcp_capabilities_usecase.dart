import '../models/mcp_prompt.dart';
import '../models/mcp_resource.dart';
import '../models/mcp_tool.dart';
import '../server/mcp_session_manager.dart';

/// Discovers the capabilities of a connected MCP server: its tools, prompts,
/// and resources. Returns a structured snapshot for UI/tooling.
class DiscoverMcpCapabilitiesUseCase {
  final McpSessionManager sessionManager;

  DiscoverMcpCapabilitiesUseCase(this.sessionManager);

  Future<McpCapabilitySnapshot> execute(String serverId) async {
    final session = sessionManager.sessionFor(serverId);
    if (session == null || !session.isConnected) {
      await sessionManager.connect(serverId);
    }
    final client = sessionManager.clientFor(serverId);

    final caps = sessionManager.sessionFor(serverId)?.capabilities;
    return McpCapabilitySnapshot(
      serverId: serverId,
      tools: (caps?.tools ?? false) ? await client.listTools() : const [],
      prompts: (caps?.prompts ?? false) ? await client.listPrompts() : const [],
      resources:
          (caps?.resources ?? false) ? await client.listResources() : const [],
    );
  }
}

/// Snapshot of a server's discoverable capabilities.
class McpCapabilitySnapshot {
  final String serverId;
  final List<McpTool> tools;
  final List<McpPrompt> prompts;
  final List<McpResource> resources;

  const McpCapabilitySnapshot({
    required this.serverId,
    this.tools = const [],
    this.prompts = const [],
    this.resources = const [],
  });

  Map<String, dynamic> toJson() => {
        'serverId': serverId,
        'tools': tools.map((t) => t.toJson()).toList(),
        'prompts': prompts.map((p) => p.toJson()).toList(),
        'resources': resources.map((r) => r.toJson()).toList(),
      };
}
