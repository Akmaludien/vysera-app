import '../security/aes_encryption_manager.dart';
import '../security/secure_key_storage.dart';

class LocalDatabaseService {
  final SecureKeyStorage keyStorage;
  final AES256EncryptionManager encryptionManager;
  final Map<String, String> _localStore = {};
  bool _isInitialized = false;

  LocalDatabaseService({
    required this.keyStorage,
    required this.encryptionManager,
  });

  Future<void> initialize() async {
    _isInitialized = true;
  }

  bool get isInitialized => _isInitialized;

  Future<void> putEncrypted(String id, String rawContent) async {
    final key = await keyStorage.getMasterKey();
    final encrypted = encryptionManager.encryptPayload(rawContent, key ?? '');
    _localStore[id] = encrypted;
  }

  Future<String?> getDecrypted(String id) async {
    final encrypted = _localStore[id];
    if (encrypted == null) return null;
    final key = await keyStorage.getMasterKey();
    return encryptionManager.decryptPayload(encrypted, key ?? '');
  }

  int get recordCount => _localStore.length;
}
