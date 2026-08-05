import '../../../domain/entities/settings_entity.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Partially updates the base (legacy) settings via a pure transform.
class UpdateBaseSettingsUseCase {
  final SettingsService service;

  UpdateBaseSettingsUseCase(this.service);

  Future<AppSettings> execute(
      SettingsEntity Function(SettingsEntity base) transform) {
    return service.updateBase(transform);
  }
}
