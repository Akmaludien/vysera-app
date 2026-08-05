/// A resource exposed by an MCP server (`resources/list`).
class McpResource {
  /// Resource URI (e.g. `file:///workspace/plan.md` or `note://n1`).
  final String uri;

  /// Human-readable name.
  final String name;

  /// Optional MIME type (e.g. `text/markdown`, `application/json`).
  final String? mimeType;

  /// Optional description.
  final String? description;

  const McpResource({
    required this.uri,
    required this.name,
    this.mimeType,
    this.description,
  });

  Map<String, dynamic> toJson() => {
        'uri': uri,
        'name': name,
        'mimeType': mimeType,
        'description': description,
      }..removeWhere((_, v) => v == null);

  factory McpResource.fromJson(Map<String, dynamic> json) {
    return McpResource(
      uri: json['uri'] as String,
      name: json['name'] as String,
      mimeType: json['mimeType'] as String?,
      description: json['description'] as String?,
    );
  }
}

/// The content returned by `resources/read` or `prompts/get`.
///
/// Mirrors the MCP content block: a resource/prompt read returns a list of
/// text/image content blocks. Only text is materialized in this client;
/// image blocks are kept as opaque metadata for future rendering.
class McpResourceContent {
  final String? text;
  final String? mimeType;
  final String? uri;
  final bool isError;

  const McpResourceContent({
    this.text,
    this.mimeType,
    this.uri,
    this.isError = false,
  });

  factory McpResourceContent.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'text';
    final isError = json['isError'] as bool? ?? false;
    if (type == 'image') {
      // Opaque image block: keep metadata only (data is base64, not decoded).
      return McpResourceContent(
        mimeType: json['mimeType'] as String?,
        uri: json['uri'] as String?,
        isError: isError,
      );
    }
    return McpResourceContent(
      text: json['text'] as String?,
      mimeType: json['mimeType'] as String?,
      uri: json['uri'] as String?,
      isError: isError,
    );
  }
}

/// The result of reading a resource or getting a prompt.
class McpResourceResult {
  final List<McpResourceContent> contents;
  final bool isError;

  const McpResourceResult({this.contents = const [], this.isError = false});

  String get text => contents
      .where((c) => c.text != null)
      .map((c) => c.text!)
      .join('\n');

  Map<String, dynamic> toJson() => {
        'contents': contents
            .map((c) => {
                  'type': c.text != null ? 'text' : 'image',
                  if (c.text != null) 'text': c.text,
                  if (c.mimeType != null) 'mimeType': c.mimeType,
                  if (c.uri != null) 'uri': c.uri,
                  if (c.isError) 'isError': true,
                })
            .toList(),
        if (isError) 'isError': true,
      };

  factory McpResourceResult.fromJson(Map<String, dynamic> json) {
    final contents = (json['contents'] as List<dynamic>? ?? const [])
        .map((e) => McpResourceContent.fromJson(e as Map<String, dynamic>))
        .toList();
    return McpResourceResult(
      contents: contents,
      isError: json['isError'] as bool? ?? false,
    );
  }
}
