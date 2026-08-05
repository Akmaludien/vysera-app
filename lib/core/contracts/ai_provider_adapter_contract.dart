enum AIProviderType { openai, anthropic, gemini, ollama }

class AIMessage {
  final String role; // 'user' | 'assistant' | 'system'
  final String content;

  const AIMessage({
    required this.role,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
    'role': role,
    'content': content,
  };

  factory AIMessage.fromJson(Map<String, dynamic> json) => AIMessage(
    role: json['role'] as String? ?? 'user',
    content: json['content'] as String? ?? '',
  );
}

class AIResponse {
  final String content;
  final String providerName;
  final String modelName;
  final int tokenUsage;

  const AIResponse({
    required this.content,
    required this.providerName,
    required this.modelName,
    this.tokenUsage = 0,
  });
}

abstract class IAIProviderAdapter {
  AIProviderType get providerType;
  String get providerName;
  Future<AIResponse> generateResponse({
    required List<AIMessage> messages,
    required String apiKey,
    String? modelOverride,
  });
}
