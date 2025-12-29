import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'intermediate_page.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // Import flutter_secure_storage package

class ForgetRegistrationPage extends StatefulWidget {
  @override
  _ForgetRegistrationPageState createState() => _ForgetRegistrationPageState();
}

class _ForgetRegistrationPageState extends State<ForgetRegistrationPage> {
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _friendController = TextEditingController();
  final FlutterSecureStorage _storage = FlutterSecureStorage(); // Instantiate FlutterSecureStorage

  bool _areAnswersEntered() {
    return _placeController.text.isNotEmpty && _friendController.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          ' Forget Registration Page',
          style: TextStyle(
            fontFamily: 'top page',
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.grey),
      ),
      body: Container(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Which is your favorite place?',
                style: TextStyle(
                  fontFamily: 'Trajan Pro',
                  fontSize: 20,
                ),
              ),
              StyledTextBox(controller: _placeController),
              const SizedBox(height: 35),
              const Text(
                'Who is your childhood best friend?',
                style: TextStyle(
                  fontFamily: 'Trajan Pro',
                  fontSize: 20,
                ),
              ),
              StyledTextBox(controller: _friendController),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: () {
                  if (_areAnswersEntered()) {
                    _saveAnswers(context);
                  }
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(
                    _areAnswersEntered() ? Colors.grey : Colors.black,
                  ),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
                child: const Text(
                  'Save Answers',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveAnswers(BuildContext context) async {
    final Box box = await Hive.openBox('pasbox');

    String favoritePlaceHex = _stringToHex(_placeController.text);
    String bestFriendHex = _stringToHex(_friendController.text);

    String encryptedFavoritePlace = await _encryptAES(favoritePlaceHex);
    String encryptedBestFriend = await _encryptAES(bestFriendHex);

    await box.put('favoritePlace', encryptedFavoritePlace);
    await box.put('bestFriend', encryptedBestFriend);
    await box.put('registered', true);

    await box.close();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => IntermediatePage()),
    );
  }

  String _stringToHex(String text) {
    return text.codeUnits.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
  }

  Future<String> _encryptAES(String data) async {
    // Retrieve encryption key and IV key from secure storage
    final String? encryptionKey = await _storage.read(key: 'encryption_key');
    final String? ivKey = await _storage.read(key: 'iv_key');

    if (encryptionKey == null || ivKey == null) {
      throw Exception("Encryption key or IV key not found in secure storage.");
    }

    final key = encrypt.Key.fromUtf8(encryptionKey);
    final iv = encrypt.IV.fromUtf8(ivKey);

    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
    final encrypted = encrypter.encrypt(data, iv: iv);

    return encrypted.base64;
  }
}

class StyledTextBox extends StatelessWidget {
  final TextEditingController controller;

  const StyledTextBox({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextFormField(
        controller: controller,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.all(12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            borderSide: BorderSide(color: Colors.black),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            borderSide: BorderSide(color: Colors.black),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            borderSide: BorderSide(color: Colors.black),
          ),
          hintText: 'Enter your answer',
          hintStyle: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
