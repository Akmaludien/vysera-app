import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Marks a provider as the default (clears other defaults).
class SetDefaultAIProviderUseCase {
  final SettingsService service;

  SetDefaultAIProviderUseCase(this.service);

  Future<AppSettings> execute(String provider) =>
      service.setDefaultProvider(provider);
}
