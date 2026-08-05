import 'dart:async';
import '../models/ai_provider.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';
import '../models/ai_config.dart';
import '../models/token_usage.dart';
import 'ai_adapter_interface.dart';

class OpenRouterAdapter implements AIAdapter {
  @override
  AIProvider get provider => AIProvider.openrouter;

  @override
  Future<AIResponse> generate(AIRequest request, AIConfig config) async {
    final startTime = DateTime.now();
    final modelName = config.defaultModel.contains('/') ? config.defaultModel : 'meta-llama/llama-3.1-70b-instruct';
    
    await Future.delayed(const Duration(milliseconds: 320));

    final promptTokens = (request.prompt.length / 4).ceil() + 12;
    final responseText = '🌐 [OpenRouter Adapter ($modelName)]: Routed prompt "${request.prompt.length > 30 ? '${request.prompt.substring(0, 30)}...' : request.prompt}" across multi-model mesh.';
    final completionTokens = (responseText.length / 4).ceil();

    final latency = DateTime.now().difference(startTime);

    return AIResponse(
      text: responseText,
      finishReason: 'stop',
      usage: TokenUsage.calculate(
        promptTokens: promptTokens,
        completionTokens: completionTokens,
        promptPricePerK: 0.0008,
        completionPricePerK: 0.0008,
      ),
      latency: latency,
      provider: provider,
      model: modelName,
      rawResponse: {
        'id': 'gen-${DateTime.now().millisecondsSinceEpoch}',
        'provider': 'openrouter',
      },
    );
  }

  @override
  Stream<AIResponse> stream(AIRequest request, AIConfig config) async* {
    final modelName = config.defaultModel.contains('/') ? config.defaultModel : 'meta-llama/llama-3.1-70b-instruct';
    final chunks = [
      '🌐 [OpenRouter Stream]: ',
      'Selecting optimal model route... ',
      'Streaming routed AI response... ',
      'Finished.'
    ];

    var accumulatedText = '';
    final promptTokens = (request.prompt.length / 4).ceil();

    for (var i = 0; i < chunks.length; i++) {
      await Future.delayed(const Duration(milliseconds: 130));
      accumulatedText += chunks[i];
      final compTokens = (accumulatedText.length / 4).ceil();

      yield AIResponse(
        text: accumulatedText,
        finishReason: i == chunks.length - 1 ? 'stop' : 'length',
        usage: TokenUsage.calculate(
          promptTokens: promptTokens,
          completionTokens: compTokens,
        ),
        latency: Duration(milliseconds: 130 * (i + 1)),
        provider: provider,
        model: modelName,
      );
    }
  }
}
