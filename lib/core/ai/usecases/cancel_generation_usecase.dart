import '../services/ai_service.dart';

class CancelGenerationUseCase {
  final AIService service;

  CancelGenerationUseCase(this.service);

  void execute() {
    service.cancel();
  }
}
