import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/settings_entity.dart';
import 'package:vysera/core/settings/data/repositories/settings_storage_repository.dart';
import 'package:vysera/core/settings/data/services/settings_service_impl.dart';
import 'package:vysera/core/settings/data/storage/in_memory_settings_storage.dart';
import 'package:vysera/core/settings/domain/entities/ai_provider_config.dart';
import 'package:vysera/core/settings/domain/entities/app_settings.dart';
import 'package:vysera/core/settings/domain/services/settings_service.dart';

void main() {
  late InMemorySettingsStorage storage;
  late SettingsServiceImpl service;

  setUp(() {
    storage = InMemorySettingsStorage();
    service = SettingsServiceImpl(
      repository: SettingsStorageRepository(storage: storage),
    );
  });

  AppSettings baseSettings() {
    final now = DateTime.now();
    return AppSettings(
      base: SettingsEntity(
        id: 'global_user_settings',
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  group('SettingsStorageRepository', () {
    test('returns defaults on first read and persists them', () async {
      final settings = await service.getSettings();
      expect(settings.theme, 'light');
      expect(settings.language, 'id');
      expect(settings.autoSaveInterval, 30);
      // Second read should now come from storage.
      final again = await service.getSettings();
      expect(again.id, 'global_user_settings');
    });

    test('recovers from corrupt payload with defaults', () async {
      await storage.write('vysera.settings.v1', '{not valid json');
      final settings = await service.getSettings();
      expect(settings.theme, 'light');
    });
  });

  group('SettingsServiceImpl', () {
    test('updateBase transforms only the base entity', () async {
      final updated = await service.updateBase(
        (base) => base.copyWith(theme: 'dark', language: 'en'),
      );
      expect(updated.theme, 'dark');
      expect(updated.language, 'en');
    });

    test('rejects invalid settings with SettingsException', () async {
      final invalid = baseSettings().copyWith(
        base: baseSettings().base.copyWith(theme: 'neon'),
      );
      expect(
        () => service.updateSettings(invalid),
        throwsA(isA<SettingsException>()),
      );
    });

    test('saveAIProvider upserts and enforces single default', () async {
      await service.saveAIProvider(
        const AIProviderConfig(
          provider: 'openai',
          apiKey: 'sk-a',
          enabled: true,
          isDefault: true,
        ),
      );
      await service.saveAIProvider(
        const AIProviderConfig(
          provider: 'anthropic',
          apiKey: 'sk-b',
          enabled: true,
          isDefault: true,
        ),
      );

      final settings = await service.getSettings();
      expect(settings.aiProviders.length, 2);
      final defaults = settings.aiProviders.where((p) => p.isDefault).toList();
      expect(defaults.length, 1);
      expect(defaults.single.provider, 'anthropic');
    });

    test('removeAIProvider removes the config', () async {
      await service.saveAIProvider(
        const AIProviderConfig(provider: 'openai', apiKey: 'k', enabled: true),
      );
      await service.removeAIProvider('openai');
      final settings = await service.getSettings();
      expect(settings.aiProviders, isEmpty);
    });

    test('export then import round trips settings', () async {
      await service.saveAIProvider(
        const AIProviderConfig(
          provider: 'openai',
          apiKey: 'sk-secret',
          baseUrl: 'https://api.openai.com/v1',
          enabled: true,
        ),
      );

      final exported = service.exportSettings(maskSecrets: false);
      final map = jsonDecode(exported) as Map<String, dynamic>;
      expect(map['app'], 'Vysera');
      expect(map['schema'], 'vysera.settings.export');

      final data = map['data'] as Map<String, dynamic>;
      final providers = data['aiProviders'] as List;
      expect(providers, isNotEmpty);
      // Unmasked export keeps the API key for true round-trip.
      expect((providers.first as Map)['apiKey'], 'sk-secret');

      // Masked export nulls the secret.
      final maskedMap =
          jsonDecode(service.exportSettings(maskSecrets: true)) as Map<String, dynamic>;
      final maskedProviders = (maskedMap['data'] as Map)['aiProviders'] as List;
      expect((maskedProviders.first as Map)['apiKey'], isNull);

      // Import into a fresh service.
      final freshService = SettingsServiceImpl(
        repository: SettingsStorageRepository(storage: InMemorySettingsStorage()),
      );
      final imported = await freshService.importSettings(exported);
      expect(imported.aiProviders, isNotEmpty);
      expect(imported.aiProviders.first.provider, 'openai');
    });

    test('watchSettings emits on save', () async {
      final emitted = <AppSettings>[];
      final sub = service.watchSettings().listen(emitted.add);
      await service.updateBase((base) => base.copyWith(theme: 'dark'));
      await Future<void>.delayed(Duration.zero);
      expect(emitted, isNotEmpty);
      await sub.cancel();
    });
  });
}
