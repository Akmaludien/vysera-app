/// A single JSON-RPC message exchanged with an MCP server.
///
/// MCP is JSON-RPC 2.0 over the transport. Requests have an `id`, method and
/// params; responses echo the id with a `result`; errors carry `error`.
/// Notifications are requests without an id.
class McpMessage {
  /// Request id (null for notifications and responses are matched by id).
  final int? id;

  /// JSON-RPC method (e.g. `initialize`, `tools/call`).
  final String? method;

  /// Params object for requests.
  final Map<String, dynamic>? params;

  /// Result object for responses.
  final dynamic result;

  /// Error object for error responses.
  final McpError? error;

  const McpMessage({
    this.id,
    this.method,
    this.params,
    this.result,
    this.error,
  });

  bool get isRequest => method != null;
  bool get isNotification => method != null && id == null;
  bool get isResponse => method == null && (result != null || error != null);
  bool get isErrorResponse => error != null;

  Map<String, dynamic> toJson() => {
        'jsonrpc': '2.0',
        if (id != null) 'id': id,
        if (method != null) 'method': method,
        if (params != null) 'params': params,
        if (result != null) 'result': result,
        if (error != null) 'error': error!.toJson(),
      };

  factory McpMessage.fromJson(Map<String, dynamic> json) {
    return McpMessage(
      id: json['id'] as int?,
      method: json['method'] as String?,
      params: json['params'] as Map<String, dynamic>?,
      result: json['result'],
      error: json['error'] != null
          ? McpError.fromJson(json['error'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// JSON-RPC error object.
class McpError {
  final int code;
  final String message;
  final dynamic data;

  const McpError({required this.code, required this.message, this.data});

  Map<String, dynamic> toJson() => {
        'code': code,
        'message': message,
        if (data != null) 'data': data,
      };

  factory McpError.fromJson(Map<String, dynamic> json) {
    return McpError(
      code: json['code'] as int,
      message: json['message'] as String,
      data: json['data'],
    );
  }

  @override
  String toString() => 'McpError($code): $message';
}
