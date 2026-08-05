import '../entities/settings_entity.dart';

abstract class SettingsRepository {
  Future<SettingsEntity> getSettings();
  Future<SettingsEntity> updateSettings(SettingsEntity settings);
  Future<SettingsEntity> resetSettings();
  Future<String> exportWorkspace();
  Future<bool> importWorkspace(String jsonPayload);
}
