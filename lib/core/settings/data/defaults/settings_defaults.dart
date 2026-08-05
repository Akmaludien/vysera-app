import '../../../domain/entities/settings_entity.dart';
import '../../domain/entities/app_settings.dart';

/// Factory defaults for the Settings Core.
///
/// Values mirror the legacy defaults used by `SettingsEntity` so that a
/// fresh install or a factory reset stays backward compatible.
class SettingsDefaults {
  const SettingsDefaults._();

  static const String settingsKey = 'vysera.settings.v1';

  static const String exportSchemaVersion = '1.0.0';

  /// Creates a default [AppSettings] instance with a fresh timestamp.
  static AppSettings create() {
    final now = DateTime.now();
    return AppSettings(
      base: SettingsEntity(
        id: 'global_user_settings',
        theme: 'light',
        language: 'id',
        notificationsEnabled: true,
        soundEnabled: true,
        aiAutoSuggestions: true,
        autoSaveInterval: 30,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
}
