import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Validates and persists the given settings snapshot.
class UpdateSettingsUseCase {
  final SettingsService service;

  UpdateSettingsUseCase(this.service);

  Future<AppSettings> execute(AppSettings settings) =>
      service.updateSettings(settings);
}
