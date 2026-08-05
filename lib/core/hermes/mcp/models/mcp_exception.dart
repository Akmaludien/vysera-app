/// Base exception for the MCP client subsystem.
class McpException implements Exception {
  final String message;
  const McpException(this.message);

  @override
  String toString() => 'McpException: $message';
}

/// Thrown when an MCP server cannot be reached or the transport fails.
class McpConnectionException extends McpException {
  const McpConnectionException(super.message);
}

/// Thrown when the server responds with an error frame or the protocol
/// handshake fails.
class McpProtocolException extends McpException {
  const McpProtocolException(super.message);
}

/// Thrown when a requested capability (tool/prompt/resource) is not
/// advertised by the server.
class McpCapabilityNotFoundException extends McpException {
  const McpCapabilityNotFoundException(super.message);
}

/// Thrown when the client is used before [McpClient.connect] completes.
class McpNotConnectedException extends McpException {
  const McpNotConnectedException()
      : super('MCP client is not connected. Call connect() first.');
}
