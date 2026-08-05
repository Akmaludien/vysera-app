import '../models/mcp_server_definition.dart';
import '../server/mcp_server_registry.dart';

/// Registers an MCP server definition into the client-side catalog.
///
/// Registration is declarative — it does not connect to the server. A
/// registered server becomes available for session connection and plugin
/// bridging.
class RegisterMcpServerUseCase {
  final McpServerRegistry registry;

  RegisterMcpServerUseCase(this.registry);

  void execute(McpServerDefinition definition) {
    registry.register(definition);
  }
}
