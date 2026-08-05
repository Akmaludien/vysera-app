/// An argument defined by an MCP prompt template (`prompts/list`).
class McpPromptArgument {
  final String name;
  final String? description;
  final bool required;

  const McpPromptArgument({
    required this.name,
    this.description,
    this.required = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'required': required,
      }..removeWhere((_, v) => v == null);

  factory McpPromptArgument.fromJson(Map<String, dynamic> json) {
    return McpPromptArgument(
      name: json['name'] as String,
      description: json['description'] as String?,
      required: json['required'] as bool? ?? false,
    );
  }
}

/// A prompt template exposed by an MCP server (`prompts/list`).
class McpPrompt {
  /// Prompt name (unique within the server).
  final String name;

  /// Human-readable description.
  final String? description;

  /// Arguments the prompt template accepts.
  final List<McpPromptArgument> arguments;

  const McpPrompt({
    required this.name,
    this.description,
    this.arguments = const [],
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'arguments': arguments.map((a) => a.toJson()).toList(),
      }..removeWhere((_, v) => v == null);

  factory McpPrompt.fromJson(Map<String, dynamic> json) {
    return McpPrompt(
      name: json['name'] as String,
      description: json['description'] as String?,
      arguments: (json['arguments'] as List<dynamic>? ?? const [])
          .map((e) => McpPromptArgument.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
