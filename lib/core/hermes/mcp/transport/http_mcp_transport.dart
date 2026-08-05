import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/mcp_exception.dart';
import '../models/mcp_message.dart';
import 'mcp_transport.dart';

/// JSON-RPC over HTTP(S) transport (Streamable HTTP, request/response mode).
///
/// Each JSON-RPC request is POSTed to the server URL with
/// `Content-Type: application/json` and `Accept: application/json, text/event-stream`.
/// Responses are JSON-RPC result objects; a 202 Accepted indicates the server
/// will send progress via a separate stream (handled asynchronously in a
/// future phase — this transport is HTTP-ready, not yet streaming).
///
/// Notifications are POSTed fire-and-forget. Server-initiated notifications
/// require the SSE stream, which is intentionally deferred; the [notifications]
/// stream is exposed for future streaming transport wiring.
class HttpMcpTransport implements McpTransport {
  final String url;
  final Map<String, String> headers;
  final Dio _dio;

  final StreamController<McpMessage> _notifications =
      StreamController<McpMessage>.broadcast();

  HttpMcpTransport({
    required this.url,
    this.headers = const {},
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 30),
              ),
            );

  @override
  Future<void> open() async {
    // Nothing to open eagerly — the HTTP client is stateless per request.
  }

  @override
  Future<McpMessage?> send(McpMessage message) async {
    final payload = message.toJson();
    try {
      final response = await _dio.post<dynamic>(
        url,
        data: jsonEncode(payload),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json, text/event-stream',
            ...headers,
          },
        ),
      );

      if (response.statusCode == 202) {
        // Accepted: server will stream progress later. For this phase we treat
        // it as an empty response (no result yet).
        return null;
      }

      final data = response.data;
      if (data == null) {
        if (message.isNotification) return null;
        throw const McpConnectionException('Empty response from MCP server');
      }

      final decoded = data is String ? jsonDecode(data) : data;
      if (decoded is Map<String, dynamic>) {
        return McpMessage.fromJson(decoded);
      }
      throw McpProtocolException('Unexpected MCP response shape: $decoded');
    } on DioException catch (e) {
      throw McpConnectionException(
        'HTTP MCP request failed (${e.response?.statusCode ?? e.type.name}): '
        '${e.message}',
      );
    }
  }

  @override
  Stream<McpMessage> get notifications => _notifications.stream;

  @override
  Future<void> close() async {
    await _notifications.close();
  }
}
