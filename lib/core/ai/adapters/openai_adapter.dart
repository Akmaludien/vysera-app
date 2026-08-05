import 'dart:async';
import '../models/ai_provider.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';
import '../models/ai_config.dart';
import '../models/token_usage.dart';
import 'ai_adapter_interface.dart';

class OpenAIAdapter implements AIAdapter {
  @override
  AIProvider get provider => AIProvider.openai;

  @override
  Future<AIResponse> generate(AIRequest request, AIConfig config) async {
    final startTime = DateTime.now();
    final modelName = config.defaultModel.contains('gpt') ? config.defaultModel : 'gpt-4o';
    
    // Fake transport simulation
    await Future.delayed(const Duration(milliseconds: 350));

    final promptTokens = (request.prompt.length / 4).ceil() + 10;
    final responseText = '🤖 [OpenAI Adapter ($modelName)]: Processed prompt "${request.prompt.length > 30 ? '${request.prompt.substring(0, 30)}...' : request.prompt}" with high precision.';
    final completionTokens = (responseText.length / 4).ceil();

    final latency = DateTime.now().difference(startTime);

    return AIResponse(
      text: responseText,
      finishReason: 'stop',
      usage: TokenUsage.calculate(
        promptTokens: promptTokens,
        completionTokens: completionTokens,
        promptPricePerK: 0.0025,
        completionPricePerK: 0.010,
      ),
      latency: latency,
      provider: provider,
      model: modelName,
      rawResponse: {
        'id': 'chatcmpl-${DateTime.now().millisecondsSinceEpoch}',
        'object': 'chat.completion',
        'provider': 'openai',
      },
    );
  }

  @override
  Stream<AIResponse> stream(AIRequest request, AIConfig config) async* {
    final modelName = config.defaultModel.contains('gpt') ? config.defaultModel : 'gpt-4o';
    final chunks = [
      '🤖 [OpenAI Stream]: ',
      'Analyzing workspace prompt... ',
      'Generating high quality structured AI output. ',
      'Done.'
    ];

    var accumulatedText = '';
    var promptTokens = (request.prompt.length / 4).ceil();

    for (var i = 0; i < chunks.length; i++) {
      await Future.delayed(const Duration(milliseconds: 150));
      accumulatedText += chunks[i];
      final compTokens = (accumulatedText.length / 4).ceil();

      yield AIResponse(
        text: accumulatedText,
        finishReason: i == chunks.length - 1 ? 'stop' : 'length',
        usage: TokenUsage.calculate(
          promptTokens: promptTokens,
          completionTokens: compTokens,
        ),
        latency: Duration(milliseconds: 150 * (i + 1)),
        provider: provider,
        model: modelName,
      );
    }
  }
}
