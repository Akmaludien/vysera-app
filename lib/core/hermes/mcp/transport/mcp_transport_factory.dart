import '../models/mcp_exception.dart';
import '../models/mcp_server_definition.dart';
import 'http_mcp_transport.dart';
import 'mcp_transport.dart';
import 'stdio_mcp_transport.dart';

/// Creates the appropriate [McpTransport] for a server definition.
///
/// This is the single place where transport selection happens, keeping the
/// client and registry transport-agnostic (Open/Closed: adding a new transport
/// only requires extending this factory).
class McpTransportFactory {
  const McpTransportFactory();

  McpTransport create(McpServerDefinition definition) {
    switch (definition.transportType) {
      case McpTransportType.stdio:
        final command = definition.command;
        if (command == null || command.isEmpty) {
          throw const McpException(
            'Stdio MCP server definition requires a command',
          );
        }
        return StdioMcpTransport(
          command: command,
          args: definition.args,
          env: definition.env,
        );
      case McpTransportType.http:
        final url = definition.url;
        if (url == null || url.isEmpty) {
          throw const McpException(
            'HTTP MCP server definition requires a url',
          );
        }
        return HttpMcpTransport(url: url, headers: definition.headers);
    }
  }
}
