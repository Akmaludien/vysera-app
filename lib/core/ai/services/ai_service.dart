import '../models/ai_request.dart';
import '../models/ai_response.dart';
import '../models/token_usage.dart';

abstract class AIService {
  Future<AIResponse> generate(AIRequest request);

  Stream<AIResponse> stream(AIRequest request);

  void cancel();

  TokenUsage get totalUsage;
}
