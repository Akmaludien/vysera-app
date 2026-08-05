class SecureKeyStorage {
  String? _masterKey;

  Future<void> saveMasterKey(String key) async {
    _masterKey = key;
  }

  Future<String?> getMasterKey() async {
    return _masterKey ?? 'vysera_local_master_key_256bit_secret';
  }

  Future<void> deleteMasterKey() async {
    _masterKey = null;
  }
}
