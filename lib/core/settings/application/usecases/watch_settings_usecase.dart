import '../../domain/entities/app_settings.dart';
import '../../domain/services/settings_service.dart';

/// Watches settings changes.
class WatchSettingsUseCase {
  final SettingsService service;

  WatchSettingsUseCase(this.service);

  Stream<AppSettings> execute() => service.watchSettings();
}
