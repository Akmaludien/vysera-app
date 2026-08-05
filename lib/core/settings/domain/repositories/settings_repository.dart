import '../entities/app_settings.dart';

/// Repository contract for loading and persisting application settings.
///
/// This is the domain-level port used by the Settings Core. Implementations
/// (e.g. Isar-backed, file-backed, in-memory) live in the data layer.
abstract class SettingsRepository {
  /// Loads the current settings; returns defaults when none exist.
  Future<AppSettings> getSettings();

  /// Persists the given settings and returns the stored snapshot.
  Future<AppSettings> saveSettings(AppSettings settings);

  /// Restores factory defaults and returns them.
  Future<AppSettings> resetSettings();

  /// Watches settings changes. Defaults to a single-emission stream.
  Stream<AppSettings> watchSettings();
}
