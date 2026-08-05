import '../client/mcp_client.dart';
import '../models/mcp_exception.dart';
import '../models/mcp_session.dart';
import '../transport/mcp_transport_factory.dart';
import 'mcp_server_registry.dart';

/// Owns the lifecycle of MCP client sessions.
///
/// Given a [McpServerRegistry] (definitions) and a [McpTransportFactory], the
/// session manager:
///   * connects to a server on demand — builds a transport, creates an
///     [McpClient], runs the initialize handshake, caches the [McpSession];
///   * disconnects — closes the transport and marks the session;
///   * tracks all live sessions and exposes them for inspection;
///   * ensures one session per server id (reconnects return the live one).
///
/// This is the official MCP "session lifecycle" boundary: sessions are
/// first-class objects with a state machine, and the manager is the only
/// place that creates/destroys them.
class McpSessionManager {
  final McpServerRegistry registry;
  final McpTransportFactory transportFactory;
  final Map<String, McpClient> _clients = {};

  McpSessionManager({
    required this.registry,
    this.transportFactory = const McpTransportFactory(),
  });

  /// All live clients keyed by server id.
  Map<String, McpClient> get clients => Map.unmodifiable(_clients);

  /// All live sessions (one per connected client).
  List<McpSession> get sessions =>
      _clients.values.map((c) => c.session).whereType<McpSession>().toList();

  /// Session for [serverId], or null when not connected.
  McpSession? sessionFor(String serverId) =>
      _clients[serverId]?.session;

  /// Whether [serverId] has a live connected session.
  bool isConnected(String serverId) =>
      _clients[serverId]?.isConnected ?? false;

  /// Connects to the server with [serverId]. Returns the live session, or
  /// reconnects if the existing session is not connected.
  Future<McpSession> connect(String serverId) async {
    final existing = _clients[serverId];
    if (existing != null && existing.isConnected) {
      return existing.session!;
    }
    if (existing != null) {
      await existing.close();
      _clients.remove(serverId);
    }

    final definition = registry.find(serverId);
    if (definition == null) {
      throw McpServerNotFoundException(serverId);
    }

    final transport = transportFactory.create(definition);
    final client = McpClient(
      transport: transport,
      definition: definition,
      clientName: definition.clientName,
      clientVersion: definition.clientVersion,
      protocolVersion: definition.protocolVersion,
    );
    _clients[serverId] = client;

    try {
      return await client.connect();
    } catch (_) {
      _clients.remove(serverId);
      rethrow;
    }
  }

  /// Connects to every enabled server definition. Failures are collected and
  /// returned (connect-all is best-effort — one bad server must not block the
  /// others).
  Future<List<McpConnectResult>> connectAll() async {
    final results = <McpConnectResult>[];
    for (final definition in registry.enabled) {
      try {
        final session = await connect(definition.id);
        results.add(
          McpConnectResult(
            serverId: definition.id,
            success: true,
            session: session,
          ),
        );
      } catch (e) {
        results.add(
          McpConnectResult(
            serverId: definition.id,
            success: false,
            error: e.toString(),
          ),
        );
      }
    }
    return results;
  }

  /// Disconnects the session for [serverId].
  Future<void> disconnect(String serverId) async {
    final client = _clients.remove(serverId);
    if (client != null) {
      await client.close();
    }
  }

  /// Disconnects all live sessions.
  Future<void> disconnectAll() async {
    final clients = _clients.values.toList();
    _clients.clear();
    for (final client in clients) {
      try {
        await client.close();
      } catch (_) {
        // Best-effort teardown.
      }
    }
  }

  /// Returns the [McpClient] for [serverId], throwing when not connected.
  McpClient clientFor(String serverId) {
    final client = _clients[serverId];
    if (client == null) {
      throw McpNotConnectedException();
    }
    return client;
  }
}

/// Outcome of a single connect attempt in [McpSessionManager.connectAll].
class McpConnectResult {
  final String serverId;
  final bool success;
  final McpSession? session;
  final String? error;

  const McpConnectResult({
    required this.serverId,
    required this.success,
    this.session,
    this.error,
  });

  Map<String, dynamic> toJson() => {
        'serverId': serverId,
        'success': success,
        if (session != null) 'session': session!.toJson(),
        if (error != null) 'error': error,
      };
}
