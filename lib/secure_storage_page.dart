import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStoragePage extends StatefulWidget {
  @override
  _SecureStoragePageState createState() => _SecureStoragePageState();
}

class _SecureStoragePageState extends State<SecureStoragePage> {
  final FlutterSecureStorage _storage = FlutterSecureStorage();
  final String _encryptionKeyKey = 'encryption_key';
  final String _ivKey = 'iv_key';
  String _encryptionKey = '';
  String _iv = '';

  @override
  void initState() {
    super.initState();
    _storeKeys(); // Call _storeKeys method to store keys automatically
  }

  Future<void> _storeKeys() async {
    // Check if keys are already stored
    String? storedEncryptionKey = await _storage.read(key: _encryptionKeyKey);
    String? storedIV = await _storage.read(key: _ivKey);

    if (storedEncryptionKey == null || storedIV == null) {
      // Keys are not stored, so store them
      await _storage.write(key: _encryptionKeyKey, value: 'ondrakannukamesh');
      await _storage.write(key: _ivKey, value: 'pavileonesuryait');
    }

    // Retrieve stored keys
    _encryptionKey = await _storage.read(key: _encryptionKeyKey) ?? '';
    _iv = await _storage.read(key: _ivKey) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Secure Storage'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Encryption Key: $_encryptionKey',
              style: TextStyle(fontSize: 18),
            ),
            Text(
              'IV: $_iv',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
