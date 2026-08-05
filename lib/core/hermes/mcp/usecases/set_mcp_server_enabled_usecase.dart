import '../server/mcp_server_registry.dart';

/// Enables or disables an MCP server definition.
class SetMcpServerEnabledUseCase {
  final McpServerRegistry registry;

  SetMcpServerEnabledUseCase(this.registry);

  void execute(String serverId, {required bool enabled}) {
    registry.setEnabled(serverId, enabled);
  }

  void enable(String serverId) => execute(serverId, enabled: true);

  void disable(String serverId) => execute(serverId, enabled: false);
}
