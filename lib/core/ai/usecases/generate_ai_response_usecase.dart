import '../services/ai_service.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';

class GenerateAIResponseUseCase {
  final AIService service;

  GenerateAIResponseUseCase(this.service);

  Future<AIResponse> execute(AIRequest request) {
    return service.generate(request);
  }
}
