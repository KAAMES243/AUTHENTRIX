import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'auth_screen.dart';

class IntermediatePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _getDataFromHive(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        } else {
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                '   Intermediate Page',
                style: TextStyle(
                  fontFamily: 'top page',
                  fontSize: 24,
                  color: Colors.white,
                ),
              ),
              backgroundColor: Colors.grey[900],
              elevation: 0,
            ),
            body: Container(
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AuthScreen(selectedColors: snapshot.data as List<Color>)),
                    );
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
                    'Enter Biometric Authentication',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
      },
    );
  }

  Future<List<Color>> _getDataFromHive() async {
    final box = await Hive.openBox('registration_data');
    final List<int> colorValues = box.get('selectedColors') ?? [];
    await box.close();
    return colorValues.map((value) => Color(value)).toList();
  }
}
