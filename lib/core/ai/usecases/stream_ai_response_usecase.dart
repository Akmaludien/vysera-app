import '../services/ai_service.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';

class StreamAIResponseUseCase {
  final AIService service;

  StreamAIResponseUseCase(this.service);

  Stream<AIResponse> execute(AIRequest request) {
    return service.stream(request);
  }
}
