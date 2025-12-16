//lib/services/artisan_service.dart
import 'dart:convert';
import 'package:djangomobile/models/artisan_model.dart';
import 'package:http/http.dart' as http;
import 'api.dart';

class ArtisanService {
  // ================== CREATE ==================
  static Future<Artisan?> createArtisan(Map<String, dynamic> data) async {
    final url = Uri.parse('${Api.baseUrl}/artisan/create/');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      return Artisan.fromJson(jsonDecode(response.body));
    } else {
      print('Erreur création artisan: ${response.body}');
      return null;
    }
  }

  // ================== READ ==================
  static Future<List<Artisan>> getAllArtisans() async {
    final url = Uri.parse('${Api.baseUrl}/artisan/list/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List jsonList = jsonDecode(response.body)['artisans'];
      return jsonList.map((json) => Artisan.fromJson(json)).toList();
    } else {
      print('Erreur récupération artisans: ${response.body}');
      return [];
    }
  }

  static Future<Artisan?> getArtisan(int id) async {
    final url = Uri.parse('${Api.baseUrl}/artisan/$id/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Artisan.fromJson(jsonDecode(response.body));
    } else {
      print('Erreur récupération artisan: ${response.body}');
      return null;
    }
  }

  // ================== UPDATE ==================
  static Future<bool> updateArtisan(int id, Map<String, dynamic> data) async {
    final url = Uri.parse('${Api.baseUrl}/artisan/update/$id/');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Erreur mise à jour artisan: ${response.body}');
      return false;
    }
  }

  // ================== DELETE (soft delete) ==================
  static Future<bool> deleteArtisan(int id) async {
    final url = Uri.parse('${Api.baseUrl}/artisan/delete/$id/');
    final response = await http.delete(url);

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Erreur suppression artisan: ${response.body}');
      return false;
    }
  }
}
