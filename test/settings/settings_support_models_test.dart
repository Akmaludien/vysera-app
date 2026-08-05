import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/features/settings/models/theme_settings_model.dart';
import 'package:vysera/features/settings/models/accent_color_settings_model.dart';
import 'package:vysera/features/settings/models/language_settings_model.dart';
import 'package:vysera/features/settings/models/backup_restore_manifest_model.dart';

void main() {
  group('WP22-C Settings Support Models Unit Tests', () {
    test('ThemeSettingsModel serialization & copyWith test', () {
      const model = ThemeSettingsModel(
        mode: VyseraThemeMode.pitchBlack,
        useDynamicColor: true,
        enableAnimations: false,
        highContrast: true,
      );

      final json = model.toJson();
      expect(json['mode'], equals('pitchBlack'));
      expect(json['useDynamicColor'], isTrue);
      expect(json['enableAnimations'], isFalse);
      expect(json['highContrast'], isTrue);

      final deserialized = ThemeSettingsModel.fromJson(json);
      expect(deserialized.mode, equals(VyseraThemeMode.pitchBlack));
      expect(deserialized.highContrast, isTrue);

      final updated = model.copyWith(mode: VyseraThemeMode.light);
      expect(updated.mode, equals(VyseraThemeMode.light));
      expect(updated.highContrast, isTrue);
    });

    test('AccentColorSettingsModel preset & active color test', () {
      const model = AccentColorSettingsModel(
        selectedPreset: VyseraAccentColorPreset.oceanBlue,
      );

      expect(model.selectedPreset.label, equals('Ocean Blue'));
      expect(model.activePrimaryColor, equals(VyseraAccentColorPreset.oceanBlue.primaryColor));

      final json = model.toJson();
      expect(json['selectedPreset'], equals('oceanBlue'));

      final deserialized = AccentColorSettingsModel.fromJson(json);
      expect(deserialized.selectedPreset, equals(VyseraAccentColorPreset.oceanBlue));
    });

    test('LanguageSettingsModel serialization test', () {
      const model = LanguageSettingsModel(
        language: VyseraLanguage.indonesian,
        dateFormat: VyseraDateFormat.dmy,
        is24HourTime: true,
        firstDayOfWeek: 1,
      );

      expect(model.language.flagEmoji, equals('🇮🇩'));
      expect(model.dateFormat.pattern, equals('dd/MM/yyyy'));

      final json = model.toJson();
      final deserialized = LanguageSettingsModel.fromJson(json);
      expect(deserialized.language, equals(VyseraLanguage.indonesian));
      expect(deserialized.dateFormat, equals(VyseraDateFormat.dmy));
    });

    test('BackupRestoreManifestModel formatting & serialization test', () {
      final now = DateTime.now();
      final manifest = BackupRestoreManifestModel(
        backupId: 'backup_test_001',
        appVersion: '1.0.0',
        createdAt: now,
        scope: BackupScope.fullWorkspace,
        totalItems: 50,
        sizeInBytes: 2048576, // ~1.95 MB
        isEncrypted: true,
        checksumHex: 'abc123def456',
      );

      expect(manifest.formattedSize, contains('MB'));
      expect(manifest.isEncrypted, isTrue);

      final json = manifest.toJson();
      final deserialized = BackupRestoreManifestModel.fromJson(json);
      expect(deserialized.backupId, equals('backup_test_001'));
      expect(deserialized.totalItems, equals(50));
    });
  });
}
