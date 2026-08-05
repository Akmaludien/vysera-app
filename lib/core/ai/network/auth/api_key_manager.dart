import '../../models/ai_provider.dart';

class APIKeyManager {
  final Map<AIProvider, String> _apiKeys = {};
  String _ollamaEndpoint = 'http://localhost:11434';

  APIKeyManager({
    String? openAIKey,
    String? anthropicKey,
    String? geminiKey,
    String? openRouterKey,
    String? ollamaEndpoint,
  }) {
    if (openAIKey != null && openAIKey.isNotEmpty) {
      _apiKeys[AIProvider.openai] = openAIKey;
    }
    if (anthropicKey != null && anthropicKey.isNotEmpty) {
      _apiKeys[AIProvider.anthropic] = anthropicKey;
    }
    if (geminiKey != null && geminiKey.isNotEmpty) {
      _apiKeys[AIProvider.gemini] = geminiKey;
    }
    if (openRouterKey != null && openRouterKey.isNotEmpty) {
      _apiKeys[AIProvider.openrouter] = openRouterKey;
    }
    if (ollamaEndpoint != null && ollamaEndpoint.isNotEmpty) {
      _ollamaEndpoint = ollamaEndpoint;
    }
  }

  void setAPIKey(AIProvider provider, String key) {
    if (key.trim().isNotEmpty) {
      _apiKeys[provider] = key.trim();
    } else {
      _apiKeys.remove(provider);
    }
  }

  String? getAPIKey(AIProvider provider) {
    return _apiKeys[provider];
  }

  bool hasKey(AIProvider provider) {
    if (provider == AIProvider.ollama) return true; // Ollama uses local endpoint
    final key = _apiKeys[provider];
    return key != null && key.isNotEmpty;
  }

  String get ollamaEndpoint => _ollamaEndpoint;

  void setOllamaEndpoint(String endpoint) {
    if (endpoint.trim().isNotEmpty) {
      _ollamaEndpoint = endpoint.trim();
    }
  }

  void clearAllKeys() {
    _apiKeys.clear();
  }
}
