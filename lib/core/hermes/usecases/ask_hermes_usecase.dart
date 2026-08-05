import '../../ai/models/ai_provider.dart';
import '../../domain/entities/space_entity.dart';
import '../engine/hermes_engine.dart';
import '../models/hermes_response.dart';

class AskHermesUseCase {
  final HermesEngine engine;

  AskHermesUseCase(this.engine);

  Future<HermesResponse> execute({
    required String prompt,
    SpaceEntity? activeSpace,
    String? conversationId,
    AIProvider preferredProvider = AIProvider.openai,
    String preferredModel = 'gpt-4o',
  }) {
    return engine.processRequest(
      prompt: prompt,
      activeSpace: activeSpace,
      conversationId: conversationId,
      preferredProvider: preferredProvider,
      preferredModel: preferredModel,
    );
  }
}
