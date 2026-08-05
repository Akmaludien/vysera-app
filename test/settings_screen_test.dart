import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/settings_entity.dart';
import 'package:vysera/core/domain/repositories/settings_repository.dart';
import 'package:vysera/features/settings/models/settings_configuration_model.dart';
import 'package:vysera/features/settings/providers/settings_providers.dart';
import 'package:vysera/features/settings/screens/settings_screen.dart';
import 'package:vysera/features/today/providers/today_dashboard_providers.dart';

class _FakeSettingsRepository implements SettingsRepository {
  SettingsEntity value = SettingsEntity(
    id: 'global_user_settings',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  @override
  Future<String> exportWorkspace() async => '{"app":"Vysera"}';

  @override
  Future<SettingsEntity> getSettings() async => value;

  @override
  Future<bool> importWorkspace(String jsonPayload) async => true;

  @override
  Future<SettingsEntity> resetSettings() async {
    value = SettingsEntity(
      id: value.id,
      createdAt: value.createdAt,
      updatedAt: DateTime(2026),
    );
    return value;
  }

  @override
  Future<SettingsEntity> updateSettings(SettingsEntity settings) async {
    value = settings;
    return value;
  }
}

void main() {
  testWidgets('SettingsScreen renders without exceptions on responsive sizes',
      (tester) async {
    for (final size in const [
      Size(390, 844),
      Size(800, 1000),
      Size(1280, 900),
    ]) {
      await tester.binding.setSurfaceSize(size);
      final repository = _FakeSettingsRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [settingsRepoProvider.overrideWithValue(repository)],
          child: const MaterialApp(
            home: Scaffold(body: SettingsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('General'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('AI Provider Settings'), findsOneWidget);
      expect(find.text('Plugin Settings'), findsOneWidget);
      expect(find.text('Data & Storage'), findsOneWidget);
      expect(find.text('Privacy'), findsOneWidget);
      expect(find.text('Backup & Restore'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    await tester.binding.setSurfaceSize(null);
  });

  test('BYO provider configuration stays in Settings feature state', () async {
    final repository = _FakeSettingsRepository();
    final container = ProviderContainer(
      overrides: [settingsRepoProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(settingsNotifierProvider.notifier).loadSettings();

    const config = AiProviderSettingsModel(
      provider: AiProviderPreset.custom,
      baseUrl: 'https://local.example/v1',
      apiKey: 'secret-value-not-for-runtime',
      isEnabled: true,
    );
    container.read(settingsNotifierProvider.notifier).updateAiProvider(config);

    final state = container.read(settingsNotifierProvider);
    expect(state.configuration.aiProvider.baseUrl, config.baseUrl);
    expect(state.configuration.aiProvider.hasApiKey, isTrue);
    expect(state.configuration.aiProvider.maskedApiKey,
        isNot(contains(config.apiKey)));
    expect(repository.value.theme, 'light');
  });
}
