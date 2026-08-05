import '../../../contracts/ai_provider_adapter_contract.dart';

class AnthropicAdapter implements IAIProviderAdapter {
  @override
  AIProviderType get providerType => AIProviderType.anthropic;

  @override
  String get providerName => 'Anthropic Claude';

  @override
  Future<AIResponse> generateResponse({
    required List<AIMessage> messages,
    required String apiKey,
    String? modelOverride,
  }) async {
    final model = modelOverride ?? 'claude-3-5-sonnet';
    if (apiKey.isEmpty) {
      throw Exception('Anthropic API Key is required. Please set your BYO Key in Settings.');
    }

    final lastUserMsg = messages.lastWhere(
      (m) => m.role == 'user',
      orElse: () => const AIMessage(role: 'user', content: 'Hello'),
    );

    final responseText = '[Anthropic $model]: Processing request with ${messages.length} messages. Prompt: "${lastUserMsg.content}"';
    return AIResponse(
      content: responseText,
      providerName: providerName,
      modelName: model,
      tokenUsage: lastUserMsg.content.length ~/ 4 + 25,
    );
  }
}
