import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/settings_entity.dart';
import 'package:vysera/core/settings/domain/entities/ai_provider_config.dart';
import 'package:vysera/core/settings/domain/entities/app_settings.dart';
import 'package:vysera/core/settings/domain/validation/settings_validator.dart';

SettingsEntity _makeBase() {
  final now = DateTime.now();
  return SettingsEntity(
    id: 'global_user_settings',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('AIProviderConfig', () {
    test('detects presence of API key and base URL', () {
      const config = AIProviderConfig(
        provider: 'openai',
        apiKey: 'sk-123',
        baseUrl: 'https://api.openai.com/v1',
        enabled: true,
      );
      expect(config.hasApiKey, isTrue);
      expect(config.hasBaseUrl, isTrue);
    });

    test('masks API key for safe display/export', () {
      const config = AIProviderConfig(provider: 'openai', apiKey: 'sk-abcdefgh12345678');
      final masked = config.masked();
      expect(masked.apiKey, isNot(contains('abcdefgh')));
      expect(masked.apiKey, contains('****'));
    });

    test('null-safe copyWith', () {
      const config = AIProviderConfig(provider: 'openai', apiKey: 'k', enabled: true);
      final updated = config.copyWith(isDefault: true);
      expect(updated.isDefault, isTrue);
      expect(updated.enabled, isTrue);
      expect(updated.apiKey, 'k');
    });

    test('JSON round trip', () {
      const config = AIProviderConfig(
        provider: 'custom',
        apiKey: 'abc',
        baseUrl: 'http://localhost:11434',
        model: 'llama3',
        enabled: true,
        isDefault: true,
      );
      final restored = AIProviderConfig.fromJson(config.toJson());
      expect(restored, config);
    });
  });

  group('SettingsValidator', () {
    const validator = SettingsValidator();

    test('accepts valid defaults', () {
      final settings = AppSettings(base: _makeBase());
      expect(validator.validate(settings).isValid, isTrue);
    });

    test('rejects unsupported theme and language', () {
      final settings = AppSettings(
        base: _makeBase().copyWith(theme: 'neon', language: 'fr'),
      );
      final result = validator.validate(settings);
      expect(result.isValid, isFalse);
      expect(result.errorFor('theme'), isNotNull);
      expect(result.errorFor('language'), isNotNull);
    });

    test('rejects out-of-range auto save interval', () {
      final settings = AppSettings(base: _makeBase().copyWith(autoSaveInterval: 1));
      expect(validator.validate(settings).isValid, isFalse);
    });

    test('rejects enabled provider without API key (BYO)', () {
      final settings = AppSettings(
        base: _makeBase(),
        aiProviders: const [
          AIProviderConfig(provider: 'openai', enabled: true),
        ],
      );
      final result = validator.validate(settings);
      expect(result.isValid, isFalse);
      expect(result.errorFor('aiProviders.openai'), isNotNull);
    });

    test('accepts ollama without API key', () {
      final settings = AppSettings(
        base: _makeBase(),
        aiProviders: const [
          AIProviderConfig(provider: 'ollama', enabled: true),
        ],
      );
      expect(validator.validate(settings).isValid, isTrue);
    });

    test('rejects duplicate providers', () {
      final settings = AppSettings(
        base: _makeBase(),
        aiProviders: const [
          AIProviderConfig(provider: 'openai', apiKey: 'a', enabled: true),
          AIProviderConfig(provider: 'openai', apiKey: 'b', enabled: true),
        ],
      );
      final result = validator.validate(settings);
      expect(result.isValid, isFalse);
      expect(result.errorFor('aiProviders'), contains('Duplicate'));
    });

    test('rejects multiple default providers', () {
      final settings = AppSettings(
        base: _makeBase(),
        aiProviders: const [
          AIProviderConfig(provider: 'openai', apiKey: 'a', enabled: true, isDefault: true),
          AIProviderConfig(provider: 'anthropic', apiKey: 'b', enabled: true, isDefault: true),
        ],
      );
      final result = validator.validate(settings);
      expect(result.isValid, isFalse);
      expect(result.errorFor('aiProviders'), contains('Only one'));
    });

    test('rejects invalid base URL', () {
      final settings = AppSettings(
        base: _makeBase(),
        aiProviders: const [
          AIProviderConfig(provider: 'custom', apiKey: 'a', baseUrl: 'not-a-url', enabled: true),
        ],
      );
      final result = validator.validate(settings);
      expect(result.isValid, isFalse);
      expect(result.errorFor('aiProviders.custom.baseUrl'), isNotNull);
    });
  });
}
