import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageUtils {
  static final FlutterSecureStorage _storage = FlutterSecureStorage();
  static final String _encryptionKeyKey = 'encryption_key';
  static final String _ivKey = 'iv_key';

  static Future<void> storeKeys() async {
    // Check if keys are already stored
    String? storedEncryptionKey = await _storage.read(key: _encryptionKeyKey);
    String? storedIV = await _storage.read(key: _ivKey);

    if (storedEncryptionKey == null || storedIV == null) {
      // Keys are not stored, so store them
      await _storage.write(key: _encryptionKeyKey, value: 'ondrakannukamesh');
      await _storage.write(key: _ivKey, value: 'pavileonesuryait');
    }
  }

  static Future<String?> getEncryptionKey() async {
    return await _storage.read(key: _encryptionKeyKey);
  }

  static Future<String?> getIV() async {
    return await _storage.read(key: _ivKey);
  }
}
