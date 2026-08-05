import '../../contracts/ai_provider_adapter_contract.dart';
import 'adapters/openai_adapter.dart';
import 'adapters/anthropic_adapter.dart';
import 'adapters/gemini_adapter.dart';
import 'adapters/ollama_local_adapter.dart';

class AIServiceFactory {
  final Map<AIProviderType, IAIProviderAdapter> _adapters = {
    AIProviderType.openai: OpenAIAdapter(),
    AIProviderType.anthropic: AnthropicAdapter(),
    AIProviderType.gemini: GeminiAdapter(),
    AIProviderType.ollama: OllamaLocalAdapter(),
  };

  IAIProviderAdapter getAdapter(AIProviderType type) {
    return _adapters[type] ?? OpenAIAdapter();
  }

  List<String> getAvailableProviders() {
    return _adapters.values.map((a) => a.providerName).toList();
  }
}
