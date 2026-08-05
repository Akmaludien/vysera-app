import '../../models/ai_request.dart';
import '../../models/ai_response.dart';
import '../../models/ai_provider.dart';

abstract class AIClient {
  AIProvider get provider;

  Future<AIResponse> generate(AIRequest request);

  Stream<AIResponse> stream(AIRequest request);

  Future<bool> checkHealth();
}
