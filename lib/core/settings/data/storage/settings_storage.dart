/// Storage contract used by the Settings Core for persistence.
///
/// This mirrors the framework-agnostic [StorageService] already available in
/// `lib/core/storage/storage_service.dart`, scoped to the settings module so
/// the core does not depend on a global singleton. Any existing storage
/// implementation (Isar-backed, file-backed, in-memory) can be adapted.
abstract class SettingsStorage {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}
