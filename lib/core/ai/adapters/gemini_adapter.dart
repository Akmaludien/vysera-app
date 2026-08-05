import 'dart:async';
import '../models/ai_provider.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';
import '../models/ai_config.dart';
import '../models/token_usage.dart';
import 'ai_adapter_interface.dart';

class GeminiAdapter implements AIAdapter {
  @override
  AIProvider get provider => AIProvider.gemini;

  @override
  Future<AIResponse> generate(AIRequest request, AIConfig config) async {
    final startTime = DateTime.now();
    const modelName = 'gemini-1.5-pro';
    
    await Future.delayed(const Duration(milliseconds: 250));

    final promptTokens = (request.prompt.length / 4).ceil() + 8;
    final responseText = '✨ [Google Gemini Adapter]: Processed multimodal query "${request.prompt.length > 30 ? '${request.prompt.substring(0, 30)}...' : request.prompt}" with fast inference.';
    final completionTokens = (responseText.length / 4).ceil();

    final latency = DateTime.now().difference(startTime);

    return AIResponse(
      text: responseText,
      finishReason: 'STOP',
      usage: TokenUsage.calculate(
        promptTokens: promptTokens,
        completionTokens: completionTokens,
        promptPricePerK: 0.00125,
        completionPricePerK: 0.005,
      ),
      latency: latency,
      provider: provider,
      model: modelName,
      rawResponse: {
        'candidates': [
          {
            'finishReason': 'STOP',
            'safetyRatings': [],
          }
        ],
        'provider': 'gemini',
      },
    );
  }

  @override
  Stream<AIResponse> stream(AIRequest request, AIConfig config) async* {
    const modelName = 'gemini-1.5-pro';
    final chunks = [
      '✨ [Gemini Stream]: ',
      'Multimodal analysis active... ',
      'Formulating response stream... ',
      'Done.'
    ];

    var accumulatedText = '';
    final promptTokens = (request.prompt.length / 4).ceil();

    for (var i = 0; i < chunks.length; i++) {
      await Future.delayed(const Duration(milliseconds: 120));
      accumulatedText += chunks[i];
      final compTokens = (accumulatedText.length / 4).ceil();

      yield AIResponse(
        text: accumulatedText,
        finishReason: i == chunks.length - 1 ? 'STOP' : 'SAFETY',
        usage: TokenUsage.calculate(
          promptTokens: promptTokens,
          completionTokens: compTokens,
        ),
        latency: Duration(milliseconds: 120 * (i + 1)),
        provider: provider,
        model: modelName,
      );
    }
  }
}
