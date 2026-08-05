import '../entities/ai_provider_config.dart';
import '../entities/app_settings.dart';
import '../../../domain/entities/settings_entity.dart';

/// High-level abstraction over application configuration.
///
/// The service composes the repository with validation and exposes
/// convenience operations used by use cases and (later) by the Flutter
/// providers on WP22-A. No UI logic lives here.
abstract class SettingsService {
  /// Loads and returns the current settings.
  Future<AppSettings> getSettings();

  /// Validates and persists the given settings.
  /// Throws [SettingsException] when validation fails.
  Future<AppSettings> updateSettings(AppSettings settings);

  /// Partially updates the base (legacy) settings via a pure transform while
  /// preserving AI provider configuration and extensions.
  Future<AppSettings> updateBase(
      SettingsEntity Function(SettingsEntity base) transform);

  /// Restores factory defaults.
  Future<AppSettings> resetSettings();

  /// Watches settings changes.
  Stream<AppSettings> watchSettings();

  /// Upserts a single AI provider configuration (BYO API Key / Base URL).
  Future<AppSettings> saveAIProvider(AIProviderConfig config);

  /// Removes an AI provider configuration by identifier.
  Future<AppSettings> removeAIProvider(String provider);

  /// Marks a provider as the default; clears other defaults.
  Future<AppSettings> setDefaultProvider(String provider);

  /// Serializes settings (optionally masking secrets) for export.
  String exportSettings({bool maskSecrets = true});

  /// Parses and applies an exported settings payload.
  /// Returns the resulting settings or throws [SettingsException].
  Future<AppSettings> importSettings(String jsonPayload);
}

/// Exception thrown by the settings service on validation or persistence
/// failures.
class SettingsException implements Exception {
  final String message;

  const SettingsException(this.message);

  @override
  String toString() => 'SettingsException: $message';
}
