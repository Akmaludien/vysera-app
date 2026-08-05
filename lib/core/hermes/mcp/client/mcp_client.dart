import 'dart:async';

import '../models/mcp_capabilities.dart';
import '../models/mcp_exception.dart';
import '../models/mcp_message.dart';
import '../models/mcp_prompt.dart';
import '../models/mcp_resource.dart';
import '../models/mcp_server_definition.dart';
import '../models/mcp_session.dart';
import '../models/mcp_tool.dart';
import '../transport/mcp_transport.dart';

/// MCP protocol methods (official MCP JSON-RPC method names).
abstract final class McpMethod {
  static const initialize = 'initialize';
  static const ping = 'ping';
  static const toolsList = 'tools/list';
  static const toolsCall = 'tools/call';
  static const promptsList = 'prompts/list';
  static const promptsGet = 'prompts/get';
  static const resourcesList = 'resources/list';
  static const resourcesRead = 'resources/read';
}

/// The Model Context Protocol client.
///
/// Wraps a single [McpTransport] and drives the official MCP handshake and
/// method calls:
///   1. `initialize` — negotiate protocol version, exchange client/server info,
///      receive server capabilities.
///   2. Capability discovery — `tools/list`, `prompts/list`, `resources/list`.
///   3. Invocation — `tools/call`, `prompts/get`, `resources/read`.
///   4. Session lifecycle — [connect]/[close], [ping], state tracking via
///      [McpSession].
///
/// The client is transport-agnostic (depends on [McpTransport] only) and does
/// not know anything about Vysera plugins — the plugin bridge lives in
/// `mcp_plugin_adapter.dart`.
class McpClient {
  final McpTransport transport;
  final String clientName;
  final String clientVersion;
  final String protocolVersion;
  final McpServerDefinition definition;

  int _nextId = 1;
  McpSession? _session;

  McpClient({
    required this.transport,
    required this.definition,
    this.clientName = 'vysera-hermes',
    this.clientVersion = '1.0.0',
    this.protocolVersion = '2025-03-26',
  });

  /// Current session (null before connect).
  McpSession? get session => _session;

  bool get isConnected => _session?.isConnected ?? false;

  /// Opens the transport and performs the initialize handshake.
  Future<McpSession> connect() async {
    if (_session?.isConnected ?? false) {
      return _session!;
    }

    final session = McpSession(
      definition: definition,
      state: McpSessionState.connecting,
    );
    _session = session;

    try {
      await transport.open();
      final response = await _request(
        McpMethod.initialize,
        params: {
          'protocolVersion': protocolVersion,
          'capabilities': const {
            'tools': {'listChanged': false},
            'prompts': {'listChanged': false},
            'resources': {'subscribe': false, 'listChanged': false},
          },
          'clientInfo': {
            'name': clientName,
            'version': clientVersion,
          },
        },
      );

      final result = response as Map<String, dynamic>? ?? const {};
      final serverInfo = result['serverInfo'] as Map<String, dynamic>? ?? const {};
      final caps = result['capabilities'] as Map<String, dynamic>?;

      session
        ..state = McpSessionState.connected
        ..protocolVersion = result['protocolVersion'] as String? ?? protocolVersion
        ..capabilities = McpServerCapabilities.fromJson(caps)
        ..serverName = serverInfo['name'] as String?
        ..serverVersion = serverInfo['version'] as String?
        ..sessionId = result['sessionId'] as String?;

      return session;
    } catch (e) {
      session
        ..state = McpSessionState.failed
        ..lastActivityAt = DateTime.now();
      rethrow;
    }
  }

  /// Pings the server; returns true when a response is received.
  Future<bool> ping() async {
    _ensureConnected();
    try {
      final response = await _request(McpMethod.ping, params: const {});
      return response != null;
    } on McpException {
      return false;
    }
  }

  // --- Capability discovery ---

  /// Lists tools advertised by the server. Throws when tools are not
  /// supported.
  Future<List<McpTool>> listTools() async {
    _ensureConnected();
    _ensureCapability('tools', _session!.capabilities?.tools ?? false);
    final result = await _request(McpMethod.toolsList, params: const {});
    final tools = (result as Map<String, dynamic>?)?['tools'] as List<dynamic>?;
    return (tools ?? const [])
        .map((e) => McpTool.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Lists prompt templates. Throws when prompts are not supported.
  Future<List<McpPrompt>> listPrompts() async {
    _ensureConnected();
    _ensureCapability('prompts', _session!.capabilities?.prompts ?? false);
    final result = await _request(McpMethod.promptsList, params: const {});
    final prompts =
        (result as Map<String, dynamic>?)?['prompts'] as List<dynamic>?;
    return (prompts ?? const [])
        .map((e) => McpPrompt.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Lists resources. Throws when resources are not supported.
  Future<List<McpResource>> listResources() async {
    _ensureConnected();
    _ensureCapability('resources', _session!.capabilities?.resources ?? false);
    final result = await _request(McpMethod.resourcesList, params: const {});
    final resources =
        (result as Map<String, dynamic>?)?['resources'] as List<dynamic>?;
    return (resources ?? const [])
        .map((e) => McpResource.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // --- Invocation ---

  /// Invokes an MCP tool by name with [arguments].
  Future<McpResourceResult> callTool(
    String name, {
    Map<String, dynamic> arguments = const {},
  }) async {
    _ensureConnected();
    _ensureCapability('tools', _session!.capabilities?.tools ?? false);
    final result = await _request(
      McpMethod.toolsCall,
      params: {
        'name': name,
        'arguments': arguments,
      },
    );
    final map = result as Map<String, dynamic>? ?? const {};
    return McpResourceResult.fromJson(map);
  }

  /// Gets a prompt template by name with [arguments].
  Future<McpResourceResult> getPrompt(
    String name, {
    Map<String, dynamic> arguments = const {},
  }) async {
    _ensureConnected();
    _ensureCapability('prompts', _session!.capabilities?.prompts ?? false);
    final result = await _request(
      McpMethod.promptsGet,
      params: {
        'name': name,
        'arguments': arguments,
      },
    );
    final map = result as Map<String, dynamic>? ?? const {};
    return McpResourceResult.fromJson(map);
  }

  /// Reads a resource by URI.
  Future<McpResourceResult> readResource(String uri) async {
    _ensureConnected();
    _ensureCapability('resources', _session!.capabilities?.resources ?? false);
    final result = await _request(
      McpMethod.resourcesRead,
      params: {'uri': uri},
    );
    final map = result as Map<String, dynamic>? ?? const {};
    return McpResourceResult.fromJson(map);
  }

  /// Closes the transport and marks the session disconnected.
  Future<void> close() async {
    final session = _session;
    if (session != null && session.state != McpSessionState.disconnected) {
      session.state = McpSessionState.disconnected;
      session.lastActivityAt = DateTime.now();
    }
    await transport.close();
  }

  // --- Internals ---

  Future<dynamic> _request(String method, {required Map<String, dynamic> params}) async {
    final id = _nextId++;
    final message = McpMessage(
      id: id,
      method: method,
      params: params,
    );
    final response = await transport.send(message);
    if (response == null) {
      throw McpProtocolException('No response for "$method" (id=$id)');
    }
    if (response.isErrorResponse) {
      throw McpProtocolException(
        'MCP "$method" failed: ${response.error}',
      );
    }
    _session?.lastActivityAt = DateTime.now();
    return response.result;
  }

  void _ensureConnected() {
    if (!isConnected) {
      throw const McpNotConnectedException();
    }
  }

  void _ensureCapability(String name, bool supported) {
    if (!supported) {
      throw McpCapabilityNotFoundException(
        'MCP server does not support $name',
      );
    }
  }
}
