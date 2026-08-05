import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_provider.dart';
import '../models/ai_config.dart';
import '../models/token_usage.dart';
import '../services/ai_service.dart';
import '../services/ai_service_impl.dart';
import '../usecases/generate_ai_response_usecase.dart';
import '../usecases/stream_ai_response_usecase.dart';
import '../usecases/estimate_token_usecase.dart';
import '../usecases/cancel_generation_usecase.dart';

// --- Selected AI Provider State ---
final currentAIProviderProvider = StateProvider<AIProvider>((ref) => AIProvider.openai);

// --- Selected Model State ---
final selectedModelProvider = StateProvider<String>((ref) => 'gpt-4o');

// --- Streaming Flag State ---
final streamingProvider = StateProvider<bool>((ref) => true);

// --- Token Usage State ---
final tokenUsageProvider = StateProvider<TokenUsage>((ref) => const TokenUsage());

// --- Central AI Configuration Provider ---
final aiConfigProvider = Provider<AIConfig>((ref) {
  final provider = ref.watch(currentAIProviderProvider);
  final model = ref.watch(selectedModelProvider);
  final isStreaming = ref.watch(streamingProvider);

  return AIConfig(
    defaultProvider: provider,
    defaultModel: model,
    streamingEnabled: isStreaming,
  );
});

// --- AI Service Provider ---
final aiServiceProvider = Provider<AIService>((ref) {
  final config = ref.watch(aiConfigProvider);
  return AIServiceImpl(config: config);
});

// --- UseCase Providers ---
final generateAIResponseUseCaseProvider = Provider<GenerateAIResponseUseCase>((ref) {
  return GenerateAIResponseUseCase(ref.watch(aiServiceProvider));
});

final streamAIResponseUseCaseProvider = Provider<StreamAIResponseUseCase>((ref) {
  return StreamAIResponseUseCase(ref.watch(aiServiceProvider));
});

final estimateTokenUseCaseProvider = Provider<EstimateTokenUseCase>((ref) {
  return EstimateTokenUseCase();
});

final cancelGenerationUseCaseProvider = Provider<CancelGenerationUseCase>((ref) {
  return CancelGenerationUseCase(ref.watch(aiServiceProvider));
});
