import '../../../contracts/ai_provider_adapter_contract.dart';

class GeminiAdapter implements IAIProviderAdapter {
  @override
  AIProviderType get providerType => AIProviderType.gemini;

  @override
  String get providerName => 'Google Gemini';

  @override
  Future<AIResponse> generateResponse({
    required List<AIMessage> messages,
    required String apiKey,
    String? modelOverride,
  }) async {
    final model = modelOverride ?? 'gemini-1.5-pro';
    if (apiKey.isEmpty) {
      throw Exception('Gemini API Key is required. Please set your BYO Key in Settings.');
    }

    final lastUserMsg = messages.lastWhere(
      (m) => m.role == 'user',
      orElse: () => const AIMessage(role: 'user', content: 'Hello'),
    );

    final responseText = '[Google Gemini $model]: Executed query with ${messages.length} messages. Prompt: "${lastUserMsg.content}"';
    return AIResponse(
      content: responseText,
      providerName: providerName,
      modelName: model,
      tokenUsage: lastUserMsg.content.length ~/ 4 + 18,
    );
  }
}
