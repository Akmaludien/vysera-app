import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Restores factory defaults and returns the reset settings.
class ResetSettingsUseCase {
  final SettingsService service;

  ResetSettingsUseCase(this.service);

  Future<AppSettings> execute() => service.resetSettings();
}
