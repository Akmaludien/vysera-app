import 'dart:async';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../defaults/settings_defaults.dart';
import '../mappers/app_settings_mapper.dart';
import '../storage/settings_storage.dart';

/// [SettingsRepository] implementation backed by a [SettingsStorage].
///
/// Reads and writes the whole settings snapshot as one JSON document under
/// [SettingsDefaults.settingsKey]. Unknown/corrupt payloads gracefully fall
/// back to defaults so the app never crashes on startup.
class SettingsStorageRepository implements SettingsRepository {
  final SettingsStorage storage;
  final AppSettingsMapper mapper;

  final _controller = StreamController<AppSettings>.broadcast();

  SettingsStorageRepository({
    required this.storage,
    AppSettingsMapper? mapper,
  }) : mapper = mapper ?? const AppSettingsMapper();

  @override
  Future<AppSettings> getSettings() async {
    final raw = await storage.read(SettingsDefaults.settingsKey);
    if (raw == null || raw.trim().isEmpty) {
      final defaults = SettingsDefaults.create();
      await _persist(defaults);
      return defaults;
    }
    try {
      return mapper.decode(raw);
    } on FormatException {
      final defaults = SettingsDefaults.create();
      await _persist(defaults);
      return defaults;
    }
  }

  @override
  Future<AppSettings> saveSettings(AppSettings settings) async {
    await _persist(settings);
    return settings;
  }

  @override
  Future<AppSettings> resetSettings() async {
    final defaults = SettingsDefaults.create();
    await _persist(defaults);
    return defaults;
  }

  @override
  Stream<AppSettings> watchSettings() => _controller.stream;

  Future<void> _persist(AppSettings settings) async {
    await storage.write(
      SettingsDefaults.settingsKey,
      mapper.encode(settings, maskSecrets: false),
    );
    if (!_controller.isClosed) {
      _controller.add(settings);
    }
  }

  Future<void> dispose() => _controller.close();
}
