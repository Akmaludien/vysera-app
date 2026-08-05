import '../../../contracts/ai_provider_adapter_contract.dart';

class OpenAIAdapter implements IAIProviderAdapter {
  @override
  AIProviderType get providerType => AIProviderType.openai;

  @override
  String get providerName => 'OpenAI';

  @override
  Future<AIResponse> generateResponse({
    required List<AIMessage> messages,
    required String apiKey,
    String? modelOverride,
  }) async {
    final model = modelOverride ?? 'gpt-4o-mini';
    if (apiKey.isEmpty) {
      throw Exception('OpenAI API Key is required. Please set your BYO Key in Settings.');
    }

    final lastUserMsg = messages.lastWhere(
      (m) => m.role == 'user',
      orElse: () => const AIMessage(role: 'user', content: 'Hello'),
    );

    // Mock/Standard HTTP Adapter execution
    final responseText = '[OpenAI $model]: Received request with ${messages.length} messages. Prompt: "${lastUserMsg.content}"';
    return AIResponse(
      content: responseText,
      providerName: providerName,
      modelName: model,
      tokenUsage: lastUserMsg.content.length ~/ 4 + 20,
    );
  }
}
