import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Removes an AI provider configuration by identifier.
class RemoveAIProviderUseCase {
  final SettingsService service;

  RemoveAIProviderUseCase(this.service);

  Future<AppSettings> execute(String provider) =>
      service.removeAIProvider(provider);
}
