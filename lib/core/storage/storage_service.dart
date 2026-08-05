/// Framework-agnostic Storage Service Abstract Interface
/// Will be implemented by IsarStorageService or HiveStorageService in infrastructure layer.
abstract class StorageService {
  Future<void> init();
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
  Future<void> clear();
}
