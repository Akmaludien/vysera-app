import '../../domain/services/settings_service.dart';

/// Exports settings as a JSON string, optionally masking secrets.
class ExportSettingsUseCase {
  final SettingsService service;

  ExportSettingsUseCase(this.service);

  String execute({bool maskSecrets = true}) =>
      service.exportSettings(maskSecrets: maskSecrets);
}
