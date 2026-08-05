import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Parses and applies an exported settings payload.
class ImportSettingsUseCase {
  final SettingsService service;

  ImportSettingsUseCase(this.service);

  Future<AppSettings> execute(String jsonPayload) =>
      service.importSettings(jsonPayload);
}
