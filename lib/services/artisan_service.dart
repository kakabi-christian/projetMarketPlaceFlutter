//lib/services/artisan_service.dart
import 'dart:convert';
import 'package:djangomobile/models/artisan_kyc.dart';
import 'package:djangomobile/models/artisan_model.dart';
import 'package:http/http.dart' as http;
import 'api.dart';

import 'package:flutter/foundation.dart'; // Pour kIsWeb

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
    final url = Uri.parse('${Api.baseUrl}/artisan/');
    
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // --- ÉTAPE DE DÉBOGAGE : Affiche la réponse réussie pour vérification ---
        print('✅ Réponse API 200 reçue. URL: $url');
        print('Corps de la réponse: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}...'); // Limité à 500 caractères

        final decodedBody = jsonDecode(response.body);

        // Vérification de la structure du JSON et de la présence de la clé 'artisans'
        if (decodedBody is Map<String, dynamic> && decodedBody.containsKey('artisans')) {
          final dynamic jsonList = decodedBody['artisans'];

          if (jsonList is List) {
            // Mappage réussi
            return jsonList.map((json) => Artisan.fromJson(json)).toList();
          } else {
            print('❌ Erreur structure JSON: La clé "artisans" existe mais n\'est pas une liste.');
            return [];
          }

        } else {
          print('❌ Erreur structure JSON: La clé "artisans" est manquante ou le corps n\'est pas un objet JSON valide.');
          return [];
        }

      } else {
        // En cas de 404, 500, etc.
        print('❌ Erreur récupération artisans (Code ${response.statusCode}): ${response.body}');
        return [];
      }
    } catch (e) {
      // Attrape les erreurs réseau (connexion refusée) ou de jsonDecode
      print('🔥 Exception lors de la récupération des artisans (Erreur Réseau/Parse) : $e');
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

  static Future<ArtisanKYC?> submitArtisanKYC({
    required int artisanId,
    required String photoProfilPath,
    required String cniPath,
  }) async {
    final url = Uri.parse('${Api.baseUrl}/artisan/kyc/submit/');
    final request = http.MultipartRequest('POST', url);

    try {
      // Ajouter le champ texte
      request.fields['artisan'] = artisanId.toString();

      // Fonction pour gérer le fichier selon la plateforme
      Future<http.MultipartFile> _createFilePart(
        String fieldName,
        String filePath,
      ) async {
        if (kIsWeb) {
          final response = await http.get(Uri.parse(filePath));
          return http.MultipartFile.fromBytes(
            fieldName,
            response.bodyBytes,
            filename: '${fieldName}_${artisanId}.jpg',
          );
        } else {
          return await http.MultipartFile.fromPath(fieldName, filePath);
        }
      }

      // Ajouter la photo de profil
      final profilePart = await _createFilePart(
        'photo_profil',
        photoProfilPath,
      );
      request.files.add(profilePart);

      // Ajouter la CNI
      final cniPart = await _createFilePart('cni', cniPath);
      request.files.add(cniPart);

      // Envoyer la requête
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return ArtisanKYC(
          id: responseData['kyc_id'] ?? 0,
          artisanId: responseData['artisan_id'] ?? artisanId,
          statut: responseData['statut'] ?? 'Pending',
          photoProfilUrl: '',
          cniUrl: '',
        );
      } else {
        print(
          'Erreur soumission KYC (${response.statusCode}): ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Exception lors de l\'upload KYC: $e');
      return null;
    }
  }
}
