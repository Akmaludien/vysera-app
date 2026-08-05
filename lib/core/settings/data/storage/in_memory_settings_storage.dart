import 'settings_storage.dart';

/// In-memory [SettingsStorage] useful for tests and for environments where no
/// durable storage is available yet. Not persisted across restarts.
class InMemorySettingsStorage implements SettingsStorage {
  final Map<String, String> _store = {};

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  Map<String, String> get store => Map.unmodifiable(_store);
}
