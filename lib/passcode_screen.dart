import 'dart:async';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'home_page.dart';
import 'forget_auth_page.dart';

class PasscodeScreen extends StatefulWidget {
  @override
  _PasscodeScreenState createState() => _PasscodeScreenState();
}

class _PasscodeScreenState extends State<PasscodeScreen> {
  List<Color> buttonColors = [
    Colors.red,
    Colors.lightGreenAccent,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.yellow,
    Colors.tealAccent,
    Colors.pink.shade200,
    Colors.indigo,
  ];

  List<int> digits = [];

  List<Color> enteredColors = [];
  List<int> correctPasscode = [];
  int? selectedColorsLimit;

  bool authenticated = false;
  int incorrectAttempts = 0;
  bool isButtonDisabled = false;

  late Timer _timer;
  int _remainingTime = 0;

  @override
  void initState() {
    super.initState();
    _initializeDigits();
    _loadCorrectPasscode();
    _disorganizeButtonColors();
    _loadSelectedColorsLimit();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _initializeDigits() {
    digits = List.generate(9, (index) => index + 1);
    digits.shuffle();
  }

  Future<void> _loadCorrectPasscode() async {
    final box = await Hive.openBox('registration_data');
    final List<int>? storedPasscode = box.get('selectedColors');
    if (storedPasscode != null) {
      setState(() {
        correctPasscode = storedPasscode;
      });
    }
  }

  Future<void> _loadSelectedColorsLimit() async {
    final box = await Hive.openBox('registration_data');
    final int? storedLimit = box.get('selectedColorsLimit');
    if (storedLimit != null) {
      setState(() {
        selectedColorsLimit = storedLimit;
      });
    }
  }

  void _disorganizeButtonColors() {
    buttonColors.shuffle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Passcode Authentication',
          style: TextStyle(
            fontFamily: 'top page',
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.grey[900],
        elevation: 0,
        iconTheme: null,
      ),
      body: SingleChildScrollView(
        child: Container(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(height: 70.0),
                if (incorrectAttempts >= 5 || isButtonDisabled)
                  Text(
                    'Try again in $_remainingTime seconds',
                    style: const TextStyle(
                      fontSize: 18.0,
                      color: Colors.red,
                    ),
                  ),
                SizedBox(height: 10.0),
                Text(
                  authenticated ? 'Welcome!' : ' Enter Passcode',
                  style: const TextStyle(
                    fontSize: 22.0,
                  ),
                ),
                const SizedBox(height: 20.0),
                GridView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(18),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 13.0,
                    mainAxisSpacing: 10.0,
                  ),
                  itemCount: buttonColors.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildPasscodeButton(buttonColors[index]);
                  },
                ),
                const SizedBox(height: 20.0),
                Text(
                  authenticated ? '' : 'Incorrect attempt: $incorrectAttempts',
                  style: const TextStyle(
                    fontSize: 18.0,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 20.0),
                if (incorrectAttempts >= 3 || isButtonDisabled)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ForgetAuthPage()),
                      );
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(Colors.white),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                    ),
                    child: const Text(
                      'Forgot Password',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasscodeButton(Color color) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: SizedBox(
        width: 70.0,
        height: 70.0,
        child: TextButton(
          onPressed: isButtonDisabled ? null : () {
            if (!authenticated) {
              _addPasscodeColor(color);
            }
          },
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all<Color>(color),
            shape: MaterialStateProperty.all<OutlinedBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            overlayColor: MaterialStateProperty.all<Color>(Colors.transparent),
          ),
          child: const SizedBox(),
        ),
      ),
    );
  }

  void _addPasscodeColor(Color color) {
    setState(() {
      if (selectedColorsLimit != null && enteredColors.length < selectedColorsLimit!) {
        enteredColors.add(color);
        if (enteredColors.length == selectedColorsLimit) {
          _authenticatePasscode();
        }
      }
      buttonColors.shuffle();
    });
  }

  void _authenticatePasscode() {
    if (const ListEquality().equals(
        enteredColors.map((color) => color.value).toList(), correctPasscode)) {
      setState(() {
        authenticated = true;
        enteredColors.clear();
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    } else {
      setState(() {
        incorrectAttempts++;
        enteredColors.clear();
        _disorganizeButtonColors();
        if (incorrectAttempts >= 8) {
          isButtonDisabled = true;
        } else if (incorrectAttempts >= 5) {
          isButtonDisabled = true;
          _startTimer();
        }
      });
    }
  }

  void _startTimer() {
    const duration = Duration(seconds: 15);
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingTime == 0) {
          timer.cancel();
          isButtonDisabled = false;
        } else {
          _remainingTime--;
        }
      });
    });
    _remainingTime = duration.inSeconds;
  }
}
