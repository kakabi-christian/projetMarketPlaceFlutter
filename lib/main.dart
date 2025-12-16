import 'package:djangomobile/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'screens/register_screen.dart'; // Assure-toi que le chemin est correct
import 'screens/choice_register_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // 🔹 On démarre sur l'écran de choix d'inscription
      home: const LoginScreen(),
    );
  }
}
