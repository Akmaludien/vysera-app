import 'dart:async';
import '../models/ai_provider.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';
import '../models/ai_config.dart';
import '../models/token_usage.dart';
import 'ai_adapter_interface.dart';

class AnthropicAdapter implements AIAdapter {
  @override
  AIProvider get provider => AIProvider.anthropic;

  @override
  Future<AIResponse> generate(AIRequest request, AIConfig config) async {
    final startTime = DateTime.now();
    const modelName = 'claude-3-5-sonnet-20241022';
    
    await Future.delayed(const Duration(milliseconds: 300));

    final promptTokens = (request.prompt.length / 4).ceil() + 15;
    final responseText = '🧠 [Anthropic Claude Adapter]: Reasoned request "${request.prompt.length > 30 ? '${request.prompt.substring(0, 30)}...' : request.prompt}" with deep context safety.';
    final completionTokens = (responseText.length / 4).ceil();

    final latency = DateTime.now().difference(startTime);

    return AIResponse(
      text: responseText,
      finishReason: 'end_turn',
      usage: TokenUsage.calculate(
        promptTokens: promptTokens,
        completionTokens: completionTokens,
        promptPricePerK: 0.003,
        completionPricePerK: 0.015,
      ),
      latency: latency,
      provider: provider,
      model: modelName,
      rawResponse: {
        'id': 'msg_${DateTime.now().millisecondsSinceEpoch}',
        'type': 'message',
        'provider': 'anthropic',
      },
    );
  }

  @override
  Stream<AIResponse> stream(AIRequest request, AIConfig config) async* {
    const modelName = 'claude-3-5-sonnet-20241022';
    final chunks = [
      '🧠 [Claude Stream]: ',
      'Understanding system context... ',
      'Formatting concise and accurate workspace response. ',
      'Completed.'
    ];

    var accumulatedText = '';
    final promptTokens = (request.prompt.length / 4).ceil();

    for (var i = 0; i < chunks.length; i++) {
      await Future.delayed(const Duration(milliseconds: 140));
      accumulatedText += chunks[i];
      final compTokens = (accumulatedText.length / 4).ceil();

      yield AIResponse(
        text: accumulatedText,
        finishReason: i == chunks.length - 1 ? 'end_turn' : 'max_tokens',
        usage: TokenUsage.calculate(
          promptTokens: promptTokens,
          completionTokens: compTokens,
        ),
        latency: Duration(milliseconds: 140 * (i + 1)),
        provider: provider,
        model: modelName,
      );
    }
  }
}
