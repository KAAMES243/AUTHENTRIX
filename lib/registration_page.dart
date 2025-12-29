import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'forget_registration_page.dart';

class RegistrationPage extends StatefulWidget {
  @override
  _RegistrationPageState createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  int? selectedColorsLimit;
  List<Color> availableColors = [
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

  List<Color> selectedColors = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '       Select Colors',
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
      body: Column(
        children: [
          const SizedBox(height: 20.0),
          Padding(
            padding: const EdgeInsets.all(25.0),
            child: TextFormField(
              decoration: InputDecoration(
                labelText: 'Enter the length of Color code',
                hintText: 'Enter a number between 2 and 10',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: Colors.black),
                ),
              ),
              keyboardType: TextInputType.number,
              onChanged: _updateSelectedColorsLimit,
            ),

          ),
          const SizedBox(height: 30.0),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: GridView.builder(
                padding: const EdgeInsets.all(18),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 20.0,
                  mainAxisSpacing: 30.0,
                ),
                itemCount: availableColors.length,
                itemBuilder: (BuildContext context, int index) {
                  final color = availableColors[index];
                  return GestureDetector(
                    onTap: selectedColorsLimit != null && selectedColors.length < selectedColorsLimit!
                        ? () => _toggleColor(color)
                        : null,                     child: Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: selectedColors.contains(color) ? Colors.black : Colors.transparent,
                          width: 2.0,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleColor(Color color) {
    if (selectedColorsLimit != null && selectedColors.length < selectedColorsLimit!) {
      setState(() {
        selectedColors.add(color);
        if (selectedColors.length == selectedColorsLimit) {
          _saveRegistrationData(selectedColors, selectedColorsLimit!);
          _navigateToForgetRegistrationPage();
        }
      }
      );
    } else {
      final grayscaleColor = Color.fromRGBO(
        ((color.red + color.green + color.blue) ~/ 3),
        ((color.red + color.green + color.blue) ~/ 3),
        ((color.red + color.green + color.blue) ~/ 3),
        1.0,
      );
      setState(() {
        selectedColors.add(grayscaleColor);
      });
    }
  }
  void _updateSelectedColorsLimit(String value) {
    final int? limit = int.tryParse(value);
    if (limit != null && (limit > 2 && limit < 10)) {
      setState(() {
        selectedColorsLimit = limit;
      });
    } else {
      setState(() {
        selectedColorsLimit = null;
      });
    }
  }

  void _saveRegistrationData(List<Color> selectedColors, int selectedColorsLimit) async {
    final box = await Hive.openBox('registration_data');
    await box.put('selectedColors', selectedColors.map((color) => color.value).toList());
    await box.put('selectedColorsLimit', selectedColorsLimit);
    await box.close();
  }


  void _navigateToForgetRegistrationPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ForgetRegistrationPage(),
      ),
    );
  }
}
