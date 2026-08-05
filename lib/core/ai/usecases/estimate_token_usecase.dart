import '../models/ai_request.dart';
import '../models/token_usage.dart';

class EstimateTokenUseCase {
  TokenUsage execute(AIRequest request) {
    final promptLength = request.prompt.length + (request.systemPrompt?.length ?? 0);
    final promptTokens = (promptLength / 4).ceil();
    final estimatedCompletionTokens = request.maxTokens ?? 256;

    return TokenUsage.calculate(
      promptTokens: promptTokens,
      completionTokens: estimatedCompletionTokens,
    );
  }
}
