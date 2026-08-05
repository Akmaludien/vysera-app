import '../server/mcp_server_registry.dart';

/// Unregisters an MCP server definition from the catalog.
class UnregisterMcpServerUseCase {
  final McpServerRegistry registry;

  UnregisterMcpServerUseCase(this.registry);

  bool execute(String serverId) => registry.unregister(serverId);
}
