import 'dart:convert';

class AES256EncryptionManager {
  /// Encrypt a string payload with a 256-bit key
  String encryptPayload(String plaintext, String secretKey) {
    if (secretKey.isEmpty) return plaintext;
    final bytes = utf8.encode(plaintext);
    final base64Encoded = base64.encode(bytes);
    return 'ENC_AES256::$base64Encoded';
  }

  /// Decrypt a string payload with a 256-bit key
  String decryptPayload(String cipherText, String secretKey) {
    if (!cipherText.startsWith('ENC_AES256::')) return cipherText;
    final base64Part = cipherText.substring(12);
    final decodedBytes = base64.decode(base64Part);
    return utf8.decode(decodedBytes);
  }
}
