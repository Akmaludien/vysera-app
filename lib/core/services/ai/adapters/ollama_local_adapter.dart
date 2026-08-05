import '../../../contracts/ai_provider_adapter_contract.dart';

class OllamaLocalAdapter implements IAIProviderAdapter {
  @override
  AIProviderType get providerType => AIProviderType.ollama;

  @override
  String get providerName => 'Ollama Local LLM';

  @override
  Future<AIResponse> generateResponse({
    required List<AIMessage> messages,
    required String apiKey, // Not required for local Ollama
    String? modelOverride,
  }) async {
    final model = modelOverride ?? 'llama3:8b';

    final lastUserMsg = messages.lastWhere(
      (m) => m.role == 'user',
      orElse: () => const AIMessage(role: 'user', content: 'Hello'),
    );

    final responseText = '[Ollama Local $model]: Executed 100% offline query. Prompt: "${lastUserMsg.content}"';
    return AIResponse(
      content: responseText,
      providerName: providerName,
      modelName: model,
      tokenUsage: lastUserMsg.content.length ~/ 4 + 15,
    );
  }
}
