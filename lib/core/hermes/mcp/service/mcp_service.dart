import '../models/mcp_prompt.dart';
import '../models/mcp_resource.dart';
import '../models/mcp_server_definition.dart';
import '../models/mcp_session.dart';
import '../models/mcp_tool.dart';
import '../plugin/mcp_plugin_adapter.dart';
import '../plugin/mcp_plugin_factory.dart';
import '../server/mcp_server_registry.dart';
import '../server/mcp_session_manager.dart';

/// Facade over the MCP client subsystem.
///
/// Higher layers (providers, use cases, Hermes) depend on this facade instead
/// of the internal client/transport/session objects. It exposes:
///   * server registry (definitions),
///   * session lifecycle (connect/disconnect),
///   * capability discovery (tools/prompts/resources),
///   * invocation (callTool/getPrompt/readResource),
///   * plugin bridging (MCP server → HermesPlugin).
class McpService {
  final McpServerRegistry registry;
  final McpSessionManager sessionManager;
  final McpPluginFactory pluginFactory;

  McpService({
    required this.registry,
    required this.sessionManager,
    required this.pluginFactory,
  });

  // --- Registry ---

  void registerServer(McpServerDefinition definition) {
    registry.register(definition);
  }

  bool unregisterServer(String serverId) => registry.unregister(serverId);

  List<McpServerDefinition> get servers => registry.all;

  List<McpServerDefinition> get enabledServers => registry.enabled;

  McpServerDefinition? server(String id) => registry.find(id);

  void setServerEnabled(String id, {required bool enabled}) {
    registry.setEnabled(id, enabled);
  }

  // --- Sessions ---

  Future<McpSession> connect(String serverId) =>
      sessionManager.connect(serverId);

  Future<List<dynamic>> connectAll() => sessionManager.connectAll();

  Future<void> disconnect(String serverId) =>
      sessionManager.disconnect(serverId);

  Future<void> disconnectAll() => sessionManager.disconnectAll();

  List<McpSession> get sessions => sessionManager.sessions;

  McpSession? sessionFor(String serverId) => sessionManager.sessionFor(serverId);

  bool isConnected(String serverId) => sessionManager.isConnected(serverId);

  // --- Capability discovery ---

  Future<List<McpTool>> listTools(String serverId) async {
    final client = sessionManager.clientFor(serverId);
    return client.listTools();
  }

  Future<List<McpPrompt>> listPrompts(String serverId) async {
    final client = sessionManager.clientFor(serverId);
    return client.listPrompts();
  }

  Future<List<McpResource>> listResources(String serverId) async {
    final client = sessionManager.clientFor(serverId);
    return client.listResources();
  }

  // --- Invocation ---

  Future<McpResourceResult> callTool(
    String serverId,
    String toolName, {
    Map<String, dynamic> arguments = const {},
  }) async {
    final client = sessionManager.clientFor(serverId);
    return client.callTool(toolName, arguments: arguments);
  }

  Future<McpResourceResult> getPrompt(
    String serverId,
    String promptName, {
    Map<String, dynamic> arguments = const {},
  }) async {
    final client = sessionManager.clientFor(serverId);
    return client.getPrompt(promptName, arguments: arguments);
  }

  Future<McpResourceResult> readResource(String serverId, String uri) async {
    final client = sessionManager.clientFor(serverId);
    return client.readResource(uri);
  }

  // --- Plugin bridging ---

  /// Builds a HermesPlugin that exposes an MCP server's tools. This is how
  /// external tools become additional plugins through the existing Plugin
  /// System.
  Future<McpPlugin> buildPlugin(
    String serverId, {
    bool connectFirst = true,
  }) async {
    final definition = registry.find(serverId);
    if (definition == null) {
      throw McpServerNotFoundException(serverId);
    }
    return pluginFactory.buildFromDefinition(
      definition,
      connectFirst: connectFirst,
    );
  }

  /// Builds a lazy plugin (connects on first tool use) for [serverId].
  McpPlugin buildLazyPlugin(String serverId) {
    final definition = registry.find(serverId);
    if (definition == null) {
      throw McpServerNotFoundException(serverId);
    }
    return pluginFactory.buildLazy(definition);
  }
}
