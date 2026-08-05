import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/mcp_exception.dart';
import '../models/mcp_message.dart';
import 'mcp_transport.dart';

/// JSON-RPC over stdio transport.
///
/// Spawns a child process and exchanges newline-delimited JSON-RPC messages
/// over its stdin/stdout. Used by MCP servers distributed as executables
/// (e.g. `npx`, `python -m`, a compiled binary). The process lifecycle is
/// fully managed here: spawn on [open], terminate on [close].
class StdioMcpTransport implements McpTransport {
  final String command;
  final List<String> args;
  final Map<String, String> env;

  Process? _process;
  StreamSubscription<String>? _lineSub;
  final StreamController<McpMessage> _notifications =
      StreamController<McpMessage>.broadcast();

  /// Pending requests awaiting a response, keyed by request id.
  final Map<int, Completer<McpMessage>> _pending = {};

  int _nextId = 1;

  StdioMcpTransport({
    required this.command,
    this.args = const [],
    this.env = const {},
  });

  int get _currentId => _nextId++;

  @override
  Future<void> open() async {
    if (_process != null) return;

    try {
      final process = await Process.start(
        command,
        args,
        environment: env.isEmpty ? null : env,
        mode: ProcessStartMode.normal,
      );
      _process = process;

      _lineSub = process.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(_handleLine, onError: _handleTransportError);

      process.stderr
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
        // Surface server logs; do not treat as protocol traffic.
        // ignore: avoid_print
        print('[Mcp:${_shortName()}] stderr: $line');
      });

      process.exitCode.then((code) {
        _handleTransportError(
          McpConnectionException(
            'MCP stdio process exited with code $code',
          ),
        );
      });
    } on ProcessException catch (e) {
      throw McpConnectionException(
        'Failed to spawn MCP server "$command": ${e.message}',
      );
    }
  }

  void _handleLine(String line) {
    if (line.trim().isEmpty) return;
    McpMessage message;
    try {
      message = McpMessage.fromJson(jsonDecode(line) as Map<String, dynamic>);
    } catch (_) {
      // Malformed line — ignore (server chatter).
      return;
    }

    if (message.isResponse) {
      final id = message.id;
      if (id != null && _pending.containsKey(id)) {
        final completer = _pending.remove(id)!;
        completer.complete(message);
      }
    } else if (message.isNotification) {
      _notifications.add(message);
    }
  }

  void _handleTransportError(Object error) {
    // Complete all pending requests with a connection error.
    final pending = _pending.values.toList();
    _pending.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.completeError(
          McpConnectionException('MCP transport error: $error'),
        );
      }
    }
  }

  @override
  Future<McpMessage?> send(McpMessage message) async {
    final process = _process;
    if (process == null) {
      throw const McpConnectionException('MCP transport is not open');
    }

    if (message.isNotification) {
      process.stdin.writeln(jsonEncode(message.toJson()));
      await process.stdin.flush();
      return null;
    }

    final id = message.id ?? _currentId;
    final completer = Completer<McpMessage>();
    _pending[id] = completer;

    final framed = message.toJson();
    framed['id'] = id;
    process.stdin.writeln(jsonEncode(framed));
    await process.stdin.flush();

    return completer.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        _pending.remove(id);
        throw McpConnectionException(
          'MCP request timed out (id=$id)',
        );
      },
    );
  }

  @override
  Stream<McpMessage> get notifications => _notifications.stream;

  @override
  Future<void> close() async {
    await _lineSub?.cancel();
    final process = _process;
    _process = null;
    if (process != null) {
      process.kill();
      await process.exitCode.timeout(
        const Duration(seconds: 3),
        onTimeout: () => -1,
      );
    }
    await _notifications.close();
    // Fail any pending requests.
    final pending = _pending.values.toList();
    _pending.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.completeError(
          const McpConnectionException('MCP transport closed'),
        );
      }
    }
  }

  String _shortName() {
    final parts = command.split(RegExp(r'[/\\]'));
    return parts.isEmpty ? command : parts.last;
  }
}
