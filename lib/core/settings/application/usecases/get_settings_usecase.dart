import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Loads the current settings.
class GetSettingsUseCase {
  final SettingsService service;

  GetSettingsUseCase(this.service);

  Future<AppSettings> execute() => service.getSettings();
}
