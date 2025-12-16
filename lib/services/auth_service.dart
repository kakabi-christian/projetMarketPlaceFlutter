// lib/services/auth_service.dart
import 'dart:convert';
import 'package:djangomobile/models/user_model.dart';
import 'package:http/http.dart' as http;
import 'api.dart';

class AuthService {
  // 🔹 Inscription client
 // 🔹 Inscription client
static Future<User?> registerClient({
  required String nom,
  required String prenom,
  required String email,
  required String password,
  String? telephone,
  String? ville,
}) async {
  try {
    final response = await http.post(
      Uri.parse(Api.baseUrl + '/auth/register/client/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'password': password,
        'telephone': telephone,
        'ville': ville,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return User.fromJson(data);
    } else {
      print('Erreur inscription : ${response.body}');
      return null;
    }
  } catch (e) {
    print('Exception inscription : $e');
    return null;
  }
}
static Future<User?> registerArtisan({
  required String nom,
  required String prenom,
  required String email,
  required String password,
  String? telephone,
  String? ville,
}) async {
  try {
    final response = await http.post(
      Uri.parse(Api.baseUrl + '/auth/register/artisan/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'password': password,
        'telephone': telephone,
        'ville': ville,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return User.fromJson(data);
    } else {
      print('Erreur inscription : ${response.body}');
      return null;
    }
  } catch (e) {
    print('Exception inscription : $e');
    return null;
  }
}


  // 🔹 Login
  static Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(Api.baseUrl + '/auth/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        print('Erreur login : ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception login : $e');
      return null;
    }
  }
}
