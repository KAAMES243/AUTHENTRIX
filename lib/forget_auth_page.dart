import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'registration_page.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'secure_storage_utils.dart'; // Import the utility class

class ForgetAuthPage extends StatefulWidget {
  @override
  _ForgetAuthPageState createState() => _ForgetAuthPageState();
}

class _ForgetAuthPageState extends State<ForgetAuthPage> {
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _friendController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          ' Forgot Auth Page',
          style: TextStyle(
            fontFamily: 'top page',
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.grey),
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
              TextField(
                controller: _placeController,
                decoration: const InputDecoration(
                  hintText: 'Enter your answer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(height: 35),
              const Text(
                'Who is your childhood best friend?',
                style: TextStyle(
                  fontFamily: 'Trajan Pro',
                  fontSize: 20,
                ),
              ),
              TextField(
                controller: _friendController,
                decoration: const InputDecoration(
                  hintText: 'Enter your answer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  _validateAnswers(context);
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(Colors.black),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
                child: const Text(
                  'Validate Answers',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _validateAnswers(BuildContext context) async {
    final Box box = await Hive.openBox('pasbox');

    final String? savedPlaceHex = box.get('favoritePlace');
    final String? savedFriendHex = box.get('bestFriend');


    String enteredPlaceHex = _stringToHex(_placeController.text);
    String enteredFriendHex = _stringToHex(_friendController.text);

    print('Entered Place Hex: $enteredPlaceHex');
    print('Entered Friend Hex: $enteredFriendHex');

    String? encryptionKey = await SecureStorageUtils.getEncryptionKey();
    String? iv = await SecureStorageUtils.getIV();

    if (encryptionKey == null || iv == null) {
      throw Exception('Encryption key or IV is null');
    }

    String enteredPlaceEncrypted = _encryptAES(enteredPlaceHex, encryptionKey, iv);
    String enteredFriendEncrypted = _encryptAES(enteredFriendHex, encryptionKey, iv);

    print('Entered Place Encrypted: $enteredPlaceEncrypted');
    print('Entered Friend Encrypted: $enteredFriendEncrypted');


    if (savedPlaceHex == enteredPlaceEncrypted && savedFriendHex == enteredFriendEncrypted) {
      _placeController.clear();
      _friendController.clear();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => RegistrationPage()),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Validation Failed'),
          content: const Text('Entered answers do not match the stored values. Please try again.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }

    await box.close();
  }


  String _stringToHex(String text) {
    return text.codeUnits.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
  }

  String _encryptAES(String data, String encryptionKey, String iv) {
    final key = encrypt.Key.fromUtf8(encryptionKey);
    final ivData = encrypt.IV.fromUtf8(iv);

    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
    final encrypted = encrypter.encrypt(data, iv: ivData);

    return encrypted.base64;
  }
}
