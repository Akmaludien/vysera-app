import '../../domain/entities/ai_provider_config.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Upserts a single AI provider configuration (BYO API Key / Base URL).
class SaveAIProviderUseCase {
  final SettingsService service;

  SaveAIProviderUseCase(this.service);

  Future<AppSettings> execute(AIProviderConfig config) =>
      service.saveAIProvider(config);
}
