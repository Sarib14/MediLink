import 'package:flutter/material.dart';

import 'screens/welcome_screen.dart';

void main() {
  runApp(const NationalHealthcareApp());
}

class NationalHealthcareApp extends StatelessWidget {
  const NationalHealthcareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'National Healthcare System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: const WelcomeScreen(),
    );
  }
}
