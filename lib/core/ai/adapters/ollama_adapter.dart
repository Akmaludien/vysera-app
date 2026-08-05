import 'dart:async';
import '../models/ai_provider.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';
import '../models/ai_config.dart';
import '../models/token_usage.dart';
import 'ai_adapter_interface.dart';

class OllamaAdapter implements AIAdapter {
  @override
  AIProvider get provider => AIProvider.ollama;

  @override
  Future<AIResponse> generate(AIRequest request, AIConfig config) async {
    final startTime = DateTime.now();
    const modelName = 'llama3:latest';
    
    await Future.delayed(const Duration(milliseconds: 200));

    final promptTokens = (request.prompt.length / 4).ceil() + 5;
    final responseText = '🦙 [Local Ollama Adapter ($modelName)]: Local-first inference for "${request.prompt.length > 30 ? '${request.prompt.substring(0, 30)}...' : request.prompt}". Zero cloud telemetry.';
    final completionTokens = (responseText.length / 4).ceil();

    final latency = DateTime.now().difference(startTime);

    return AIResponse(
      text: responseText,
      finishReason: 'stop',
      usage: TokenUsage.calculate(
        promptTokens: promptTokens,
        completionTokens: completionTokens,
        promptPricePerK: 0.0, // Local model has $0 API cost
        completionPricePerK: 0.0,
      ),
      latency: latency,
      provider: provider,
      model: modelName,
      rawResponse: {
        'model': modelName,
        'created_at': DateTime.now().toIso8601String(),
        'provider': 'ollama',
      },
    );
  }

  @override
  Stream<AIResponse> stream(AIRequest request, AIConfig config) async* {
    const modelName = 'llama3:latest';
    final chunks = [
      '🦙 [Ollama Local Stream]: ',
      'Running on local hardware... ',
      'Generating local-first response tokens... ',
      'Done.'
    ];

    var accumulatedText = '';
    final promptTokens = (request.prompt.length / 4).ceil();

    for (var i = 0; i < chunks.length; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      accumulatedText += chunks[i];
      final compTokens = (accumulatedText.length / 4).ceil();

      yield AIResponse(
        text: accumulatedText,
        finishReason: i == chunks.length - 1 ? 'stop' : 'length',
        usage: TokenUsage.calculate(
          promptTokens: promptTokens,
          completionTokens: compTokens,
          promptPricePerK: 0.0,
          completionPricePerK: 0.0,
        ),
        latency: Duration(milliseconds: 100 * (i + 1)),
        provider: provider,
        model: modelName,
      );
    }
  }
}
