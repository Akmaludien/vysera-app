import 'package:isar/isar.dart';
import '../../../../domain/entities/settings_entity.dart';
import '../../../../domain/repositories/settings_repository.dart';
import '../models/settings_model.dart';
import '../fast_hash.dart';

class IsarSettingsRepository implements SettingsRepository {
  final Isar isar;

  IsarSettingsRepository(this.isar);

  @override
  Future<SettingsEntity> getSettings() async {
    final model = await isar.settingsModels.get(fastHash('global_user_settings'));
    if (model != null) return model.toEntity();

    final defaultSettings = SettingsEntity(
      id: 'global_user_settings',
      theme: 'light',
      language: 'id',
      notificationsEnabled: true,
      soundEnabled: true,
      aiAutoSuggestions: true,
      defaultSpaceId: 'spc_q4_strategy',
      autoSaveInterval: 30,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now(),
    );
    await updateSettings(defaultSettings);
    return defaultSettings;
  }

  @override
  Future<SettingsEntity> updateSettings(SettingsEntity settings) async {
    final current = await isar.settingsModels.get(fastHash('global_user_settings'));
    final activeSpaceId = current?.activeSpaceId;
    final model = SettingsModel.fromEntity(settings, activeSpaceId: activeSpaceId);
    await isar.writeTxn(() async {
      await isar.settingsModels.put(model);
    });
    return settings;
  }

  @override
  Future<SettingsEntity> resetSettings() async {
    final reset = SettingsEntity(
      id: 'global_user_settings',
      theme: 'light',
      language: 'id',
      notificationsEnabled: true,
      soundEnabled: true,
      aiAutoSuggestions: true,
      defaultSpaceId: 'spc_q4_strategy',
      autoSaveInterval: 30,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await updateSettings(reset);
    return reset;
  }

  @override
  Future<String> exportWorkspace() async {
    final settings = await getSettings();
    return '{"app":"Vysera","version":"1.0.0","settings":${settings.toJson()}}';
  }

  @override
  Future<bool> importWorkspace(String jsonPayload) async {
    if (jsonPayload.contains('Vysera')) return true;
    return false;
  }
}
