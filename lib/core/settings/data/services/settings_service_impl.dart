import 'dart:convert';

import '../../../domain/entities/settings_entity.dart';
import '../../domain/entities/ai_provider_config.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/services/settings_service.dart';
import '../../domain/validation/settings_validator.dart';
import '../defaults/settings_defaults.dart';
import '../mappers/app_settings_mapper.dart';

/// Default [SettingsService] implementation.
///
/// Composes the repository, validator and mapper. All writes are validated
/// first; invalid settings are rejected with [SettingsException] so the
/// persisted state is always consistent. A lightweight in-memory snapshot is
/// kept so the synchronous export contract can return the latest values.
class SettingsServiceImpl implements SettingsService {
  final SettingsRepository repository;
  final SettingsValidator validator;
  final AppSettingsMapper mapper;

  AppSettings? _cache;

  SettingsServiceImpl({
    required this.repository,
    SettingsValidator? validator,
    AppSettingsMapper? mapper,
  })  : validator = validator ?? const SettingsValidator(),
        mapper = mapper ?? const AppSettingsMapper();

  @override
  Future<AppSettings> getSettings() async {
    final settings = await repository.getSettings();
    _cache = settings;
    return settings;
  }

  @override
  Future<AppSettings> updateSettings(AppSettings settings) async {
    final validation = validator.validate(settings);
    if (!validation.isValid) {
      throw SettingsException('Invalid settings: ${validation.errors}');
    }
    final saved = await repository.saveSettings(settings);
    _cache = saved;
    return saved;
  }

  @override
  Future<AppSettings> updateBase(
      SettingsEntity Function(SettingsEntity base) transform) async {
    final current = await getSettings();
    final updated = current.copyWith(base: transform(current.base));
    return updateSettings(updated);
  }

  @override
  Future<AppSettings> resetSettings() async {
    final reset = await repository.resetSettings();
    _cache = reset;
    return reset;
  }

  @override
  Stream<AppSettings> watchSettings() => repository.watchSettings();

  @override
  Future<AppSettings> saveAIProvider(AIProviderConfig config) async {
    final current = await getSettings();
    final providers = [...current.aiProviders];
    final index = providers.indexWhere((p) => p.provider == config.provider);
    if (index >= 0) {
      providers[index] = config;
    } else {
      providers.add(config);
    }
    // Keep default uniqueness: only one provider may be default.
    if (config.isDefault) {
      for (var i = 0; i < providers.length; i++) {
        if (providers[i].provider != config.provider) {
          providers[i] = providers[i].copyWith(isDefault: false);
        }
      }
    }
    return updateSettings(current.copyWith(aiProviders: providers));
  }

  @override
  Future<AppSettings> removeAIProvider(String provider) async {
    final current = await getSettings();
    final providers =
        current.aiProviders.where((p) => p.provider != provider).toList();
    return updateSettings(current.copyWith(aiProviders: providers));
  }

  @override
  Future<AppSettings> setDefaultProvider(String provider) async {
    final current = await getSettings();
    final providers = current.aiProviders.map((p) {
      return p.copyWith(isDefault: p.provider == provider);
    }).toList();
    return updateSettings(current.copyWith(aiProviders: providers));
  }

  @override
  String exportSettings({bool maskSecrets = true}) {
    final snapshot = _cache ?? SettingsDefaults.create();
    final payload = <String, dynamic>{
      'schema': 'vysera.settings.export',
      'schemaVersion': SettingsDefaults.exportSchemaVersion,
      'app': 'Vysera',
      'exportedAt': DateTime.now().toIso8601String(),
      'data': jsonDecode(mapper.encode(snapshot, maskSecrets: maskSecrets)),
    };
    return jsonEncode(payload);
  }

  @override
  Future<AppSettings> importSettings(String jsonPayload) async {
    final decoded = jsonDecode(jsonPayload);
    if (decoded is! Map<String, dynamic>) {
      throw const SettingsException('Import payload must be a JSON object.');
    }
    // Accept both the wrapped export format and a bare settings object.
    final data = decoded['data'];
    final map = data is Map<String, dynamic> ? data : decoded;
    final settings = AppSettings.fromJson(map);
    final validation = validator.validate(settings);
    if (!validation.isValid) {
      throw SettingsException(
          'Imported settings are invalid: ${validation.errors}');
    }
    final saved = await repository.saveSettings(settings);
    _cache = saved;
    return saved;
  }
}
