import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/contracts/ai_provider_adapter_contract.dart';
import 'package:vysera/core/services/ai/ai_service_factory.dart';
import 'package:vysera/core/services/ai/adapters/openai_adapter.dart';
import 'package:vysera/core/services/ai/adapters/anthropic_adapter.dart';
import 'package:vysera/core/services/ai/adapters/gemini_adapter.dart';
import 'package:vysera/core/services/ai/adapters/ollama_local_adapter.dart';

void main() {
  group('Phase 31-34 AI Core & BYO LLM Adapters Unit Tests', () {
    final factory = AIServiceFactory();
    const testMessage = AIMessage(role: 'user', content: 'What is Antigravity Architecture?');

    test('AIServiceFactory returns correct provider adapters', () {
      final openai = factory.getAdapter(AIProviderType.openai);
      expect(openai.providerType, equals(AIProviderType.openai));
      expect(openai.providerName, equals('OpenAI'));

      final anthropic = factory.getAdapter(AIProviderType.anthropic) as AnthropicAdapter;
      expect(anthropic.providerType, equals(AIProviderType.anthropic));

      final gemini = factory.getAdapter(AIProviderType.gemini) as GeminiAdapter;
      expect(gemini.providerType, equals(AIProviderType.gemini));

      final ollama = factory.getAdapter(AIProviderType.ollama);
      expect(ollama.providerType, equals(AIProviderType.ollama));
    });

    test('OpenAIAdapter requires valid API Key', () async {
      final adapter = OpenAIAdapter();
      expect(
        () async => await adapter.generateResponse(
          messages: [testMessage],
          apiKey: '',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('OllamaLocalAdapter generates offline response without API Key', () async {
      final adapter = OllamaLocalAdapter();
      final response = await adapter.generateResponse(
        messages: [testMessage],
        apiKey: '',
      );

      expect(response.providerName, equals('Ollama Local LLM'));
      expect(response.content.contains('100% offline'), equals(true));
    });
  });
}
