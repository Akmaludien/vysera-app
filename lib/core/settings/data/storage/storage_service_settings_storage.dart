import '../../../storage/storage_service.dart';
import 'settings_storage.dart';

/// Adapts the existing framework-agnostic [StorageService] into the
/// Settings Core's [SettingsStorage] port, so the module reuses whatever
/// storage backend is already wired in the app (e.g. Isar/Hive-backed
/// implementations of [StorageService]).
class StorageServiceSettingsStorage implements SettingsStorage {
  final StorageService storage;

  StorageServiceSettingsStorage(this.storage);

  @override
  Future<String?> read(String key) => storage.getString(key);

  @override
  Future<void> write(String key, String value) => storage.setString(key, value);

  @override
  Future<void> delete(String key) => storage.remove(key);
}
