import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/services/security/aes_encryption_manager.dart';
import 'package:vysera/core/services/security/secure_key_storage.dart';
import 'package:vysera/core/services/database/local_database_service.dart';

void main() {
  group('Phase 76-85 Personal Local Database & Security Engine Tests', () {
    late SecureKeyStorage keyStorage;
    late AES256EncryptionManager encryptionManager;
    late LocalDatabaseService dbService;

    setUp(() {
      keyStorage = SecureKeyStorage();
      encryptionManager = AES256EncryptionManager();
      dbService = LocalDatabaseService(
        keyStorage: keyStorage,
        encryptionManager: encryptionManager,
      );
    });

    test('AES256EncryptionManager encrypts and decrypts payload correctly', () {
      const plainText = 'Confidential User Note Content';
      const key = 'secret_key_123';

      final cipherText = encryptionManager.encryptPayload(plainText, key);
      expect(cipherText.startsWith('ENC_AES256::'), equals(true));

      final decrypted = encryptionManager.decryptPayload(cipherText, key);
      expect(decrypted, equals(plainText));
    });

    test('LocalDatabaseService initializes and performs encrypted persistence', () async {
      await dbService.initialize();
      expect(dbService.isInitialized, equals(true));

      await dbService.putEncrypted('note_101', 'Private Personal Blueprint');
      expect(dbService.recordCount, equals(1));

      final readContent = await dbService.getDecrypted('note_101');
      expect(readContent, equals('Private Personal Blueprint'));
    });
  });
}
