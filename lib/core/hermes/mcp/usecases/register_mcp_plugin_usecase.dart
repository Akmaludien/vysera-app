import '../../plugins/plugin_registry.dart';
import '../models/mcp_tool.dart';
import '../plugin/mcp_plugin_adapter.dart';
import '../server/mcp_server_registry.dart';
import '../server/mcp_session_manager.dart';

/// Registers an MCP server as a Hermes plugin through the existing plugin
/// system.
///
/// This is the integration seam that makes external tools "additional plugins":
///   1. Looks up the server definition in the MCP registry,
///   2. Connects the session and discovers the server's tools,
///   3. Builds an [McpPlugin] wrapping those tools as HermesTools,
///   4. Registers the plugin into the [PluginRegistry].
///
/// After registration, the MCP tools appear in `registry.enabledToolNames` and
/// are executed by the [PluginExecutor] exactly like builtin tools — the
/// plugin system is completely unaware it is talking to an MCP server.
class RegisterMcpPluginUseCase {
  final McpServerRegistry mcpRegistry;
  final McpSessionManager sessionManager;
  final PluginRegistry pluginRegistry;

  RegisterMcpPluginUseCase({
    required this.mcpRegistry,
    required this.sessionManager,
    required this.pluginRegistry,
  });

  /// Registers the MCP server [serverId] as a plugin.
  ///
  /// [connectFirst] controls eager (true) vs lazy (false) connection. When a
  /// server is unreachable, set [connectFirst] to false so the plugin
  /// registers with an empty tool list and connects on first tool use.
  Future<McpPlugin> execute(
    String serverId, {
    bool connectFirst = true,
    void Function()? onChanged,
  }) async {
    final definition = mcpRegistry.find(serverId);
    if (definition == null) {
      throw McpServerNotFoundException(serverId);
    }

    // If already registered as a plugin, skip (idempotent).
    final pluginId = 'mcp_$serverId';
    final existing = pluginRegistry.plugins[pluginId];
    if (existing is McpPlugin) {
      onChanged?.call();
      return existing;
    }

    final session = await sessionManager.connect(serverId);
    final capabilities = session.capabilities;
    final List<McpTool> tools = (capabilities?.tools ?? false)
        ? await sessionManager.clientFor(serverId).listTools()
        : const [];

    final plugin = McpPlugin(
      definition: definition,
      sessionManager: sessionManager,
      tools: tools
          .map(
            (tool) => McpHermesTool(
              mcpTool: tool,
              sessionManager: sessionManager,
              serverId: serverId,
            ),
          )
          .toList(),
    );

    pluginRegistry.register(plugin);
    if (connectFirst) {
      await plugin.initialize();
    }
    onChanged?.call();
    return plugin;
  }
}
