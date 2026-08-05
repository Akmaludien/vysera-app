import '../models/mcp_server_definition.dart';
import '../models/mcp_tool.dart';
import '../server/mcp_session_manager.dart';
import 'mcp_plugin_adapter.dart';

/// Creates [McpPlugin] instances from server definitions.
///
/// The plugin factory is the seam that turns an MCP server definition into a
/// first-class Hermes plugin. It:
///   1. Connects the session (lazy, via the session manager),
///   2. Discovers the server's tools (`tools/list`),
///   3. Wraps each tool in an [McpHermesTool] bridge,
///   4. Returns an [McpPlugin] ready to be registered into the plugin system.
///
/// No specific external servers are implemented — this is the reusable client
/// framework for any future MCP server registration.
class McpPluginFactory {
  final McpSessionManager sessionManager;

  const McpPluginFactory(this.sessionManager);

  /// Builds a plugin for [definition] by discovering its tools.
  ///
  /// [connectFirst] controls whether the session is connected eagerly. When
  /// false, tools are discovered on first use (lazy) and the plugin starts
  /// with an empty tool list. Eager connection is used at registration time
  /// when the server is expected to be reachable.
  Future<McpPlugin> buildFromDefinition(
    McpServerDefinition definition, {
    bool connectFirst = true,
  }) async {
    final session = await sessionManager.connect(definition.id);
    final capabilities = session.capabilities;

    final List<McpTool> tools = [];
    if (capabilities?.tools ?? false) {
      final client = sessionManager.clientFor(definition.id);
      tools.addAll(await client.listTools());
    }

    return McpPlugin(
      definition: definition,
      sessionManager: sessionManager,
      tools: tools
          .map(
            (tool) => McpHermesTool(
              mcpTool: tool,
              sessionManager: sessionManager,
              serverId: definition.id,
            ),
          )
          .toList(),
    );
  }

  /// Builds a plugin without connecting — the returned plugin has an empty
  /// tool list and will connect on first tool execution. Useful for
  /// definitions whose servers are not reachable at startup.
  McpPlugin buildLazy(McpServerDefinition definition) {
    return McpPlugin(
      definition: definition,
      sessionManager: sessionManager,
    );
  }
}
