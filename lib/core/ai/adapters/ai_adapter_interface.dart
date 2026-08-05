import '../models/ai_provider.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';
import '../models/ai_config.dart';

abstract class AIAdapter {
  AIProvider get provider;

  Future<AIResponse> generate(AIRequest request, AIConfig config);

  Stream<AIResponse> stream(AIRequest request, AIConfig config);
}
