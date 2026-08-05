import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/ai_provider.dart';
import '../../models/ai_config.dart';
import '../auth/api_key_manager.dart';
import '../clients/ai_client_interface.dart';
import '../clients/openai_client.dart';
import '../clients/anthropic_client.dart';
import '../clients/gemini_client.dart';
import '../clients/openrouter_client.dart';
import '../clients/ollama_client.dart';
import '../gateway/llm_gateway.dart';
import '../gateway/provider_health.dart';
import '../interceptors/ai_network_interceptors.dart';

// --- API Key Manager Provider ---
final apiKeyManagerProvider = Provider<APIKeyManager>((ref) {
  return APIKeyManager();
});

// --- Dio Instance Provider for AI Network Layer ---
final aiDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 15),
    ),
  );
  dio.interceptors.addAll([
    AILoggingInterceptor(),
    AIRateLimitInterceptor(),
  ]);
  return dio;
});

// --- LLM Gateway Provider ---
final llmGatewayProvider = Provider<LLMGateway>((ref) {
  final dio = ref.watch(aiDioProvider);
  final keyManager = ref.watch(apiKeyManagerProvider);

  final clients = <AIProvider, AIClient>{
    AIProvider.openai: OpenAIClient(dio: dio, keyManager: keyManager),
    AIProvider.anthropic: AnthropicClient(dio: dio, keyManager: keyManager),
    AIProvider.gemini: GeminiClient(dio: dio, keyManager: keyManager),
    AIProvider.openrouter: OpenRouterClient(dio: dio, keyManager: keyManager),
    AIProvider.ollama: OllamaClient(dio: dio, keyManager: keyManager),
  };

  const config = AIConfig();

  return LLMGateway(
    clients: clients,
    config: config,
  );
});

// --- Provider Health Monitor Provider ---
final providerHealthProvider = Provider<Map<AIProvider, ProviderHealth>>((ref) {
  final gateway = ref.watch(llmGatewayProvider);
  return gateway.healthMap;
});
