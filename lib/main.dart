import 'package:djangomobile/screens/login_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      
      // 🔹 On démarre sur l'écran de choix d'inscription
      home: const LoginScreen(),
    );
  }
}
