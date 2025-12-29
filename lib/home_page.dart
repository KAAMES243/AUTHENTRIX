import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '           Home Page',
          style: TextStyle(
            fontFamily: 'top page',
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.grey[900],
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 250),

          SizedBox(
            width: 100,
            height: 100,
            child: Image.asset(
              'assets/face_id.png',
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Welcome to the Home Page!',
              style: TextStyle(
                color: Colors.green,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
