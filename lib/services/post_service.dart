// lib/services/post_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
// Importer dart:io conditionnellement si vous le pouvez,
// sinon laissons-le en `dynamic` comme vous l'avez fait pour l'exemple.
// import 'dart:io' if (dart.library.io) 'dart:io';

import '../models/post_model.dart';
import 'api.dart';

class PostService {
  // Créer un post (supporte File sur mobile et Uint8List sur web)
  static Future<Post?> createPost({
    required int artisanId,
    required String titre,
    required String description,
    required dynamic mediaFile, // Peut être File ou Uint8List
    required String mediaType,
    required String filename,
  }) async {
    print('--- createPost START ---');
    print('Payload: {artisanId: $artisanId, titre: $titre, mediaType: $mediaType, filename: $filename, isWeb: ${kIsWeb}}');
    
    final uri = Uri.parse('${Api.baseUrl}/posts/create/');
    print('Target URL: $uri');

    try {
      var request = http.MultipartRequest('POST', uri);

      // --- 1. Ajout des champs textuels ---
      request.fields['artisan_id'] = artisanId.toString();
      request.fields['titre'] = titre;
      request.fields['description'] = description;
      request.fields['media_type'] = mediaType;
      print('Request fields set: ${request.fields}');


      http.MultipartFile multipartFile;

      // --- 2. Gestion du Fichier (Web vs Mobile) ---
      if (kIsWeb) {
        // Pour le Web : mediaFile est un Uint8List
        if (mediaFile is! Uint8List) {
          print('LOG ERROR: Sur Web, mediaFile doit être un Uint8List. Type reçu: ${mediaFile.runtimeType}');
          return null;
        }

        multipartFile = http.MultipartFile.fromBytes(
          'media_url',
          mediaFile,
          filename: filename,
        );
        print('LOG: MultipartFile créé depuis Uint8List (Web), champ: media_url, filename: $filename');
      } else {
        // Pour Mobile : mediaFile est un File
        // Assumer que mediaFile a une propriété `path` et `length()` si c'est un File.
        try {
           final file = mediaFile as dynamic; // Utilisation de dynamic pour l'exemple
          
           var stream = http.ByteStream(file.openRead());
           var length = await file.length();
           
           multipartFile = http.MultipartFile(
             'media_url',
             stream,
             length,
             filename: filename,
           );
           print('LOG: MultipartFile créé depuis File (Mobile), champ: media_url, filename: $filename, taille: $length bytes');
        } catch (e) {
          print('LOG ERROR: Échec de l\'accès aux propriétés du File (mobile). mediaFile.runtimeType: ${mediaFile.runtimeType}. Erreur: $e');
          return null;
        }
      }

      request.files.add(multipartFile);
      print('LOG: File added to request. Total files: ${request.files.length}');


      // --- 3. Envoi de la requête ---
      var streamedResponse = await request.send();
      print('LOG: Request sent to server. Awaiting response...');

      var response = await http.Response.fromStream(streamedResponse);
      print('LOG: Response received. Status code: ${response.statusCode}');
      
      // Afficher le body uniquement pour les codes d'erreur ou le succès
      if (response.statusCode != 201) {
        print('LOG ERROR BODY: ${response.body}');
      } else {
        print('LOG SUCCESS BODY (truncated): ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...');
      }

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('LOG SUCCESS: Post created successfully (ID: ${data['post']['id'] ?? 'N/A'})');
        return Post.fromJson(data['post']);
      } else {
        print('LOG FAILURE: Erreur création post. Status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('LOG FATAL EXCEPTION: Exception création post: $e');
      return null;
    } finally {
      print('--- createPost END ---');
    }
  }

  // Récupérer tous les posts
  static Future<List<Post>> getPosts({int page = 1, int pageSize = 10}) async {
    print('--- getPosts START ---');
    print('Parameters: {Page: $page, pageSize: $pageSize}');

    final uri = Uri.parse('${Api.baseUrl}/posts/?page=$page&page_size=$pageSize');
    print('Target URL: $uri');

    try {
      final response = await http.get(uri);

      print('LOG: Response received. Status code: ${response.statusCode}');

      if (response.statusCode != 200) {
        print('LOG ERROR BODY: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<Post> posts = [];
        for (var postJson in data['posts']) {
          posts.add(Post.fromJson(postJson));
        }
        print('LOG SUCCESS: Number of posts retrieved: ${posts.length}');
        return posts;
      } else {
        print('LOG FAILURE: Erreur récupération posts. Status: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('LOG FATAL EXCEPTION: Exception récupération posts: $e');
      return [];
    } finally {
      print('--- getPosts END ---');
    }
  }

  // Récupérer les posts d'un artisan spécifique
  static Future<List<Post>> getArtisanPosts(int artisanId) async {
    print('--- getArtisanPosts START ---');
    print('Parameters: {Artisan ID: $artisanId}');
    
    final uri = Uri.parse('${Api.baseUrl}/posts/?artisan_id=$artisanId');
    print('Target URL: $uri');

    try {
      final response = await http.get(uri);

      print('LOG: Response received. Status code: ${response.statusCode}');

      if (response.statusCode != 200) {
        print('LOG ERROR BODY: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<Post> posts = [];
        for (var postJson in data['posts']) {
          posts.add(Post.fromJson(postJson));
        }
        print('LOG SUCCESS: Number of artisan posts retrieved: ${posts.length}');
        return posts;
      } else {
        print('LOG FAILURE: Erreur récupération posts artisan. Status: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('LOG FATAL EXCEPTION: Exception récupération posts artisan: $e');
      return [];
    } finally {
      print('--- getArtisanPosts END ---');
    }
  }

  // Récupérer un post spécifique
  static Future<Post?> getPostDetail(int postId) async {
    print('--- getPostDetail START ---');
    print('Parameters: {Post ID: $postId}');

    final uri = Uri.parse('${Api.baseUrl}/posts/$postId/');
    print('Target URL: $uri');

    try {
      final response = await http.get(uri);

      print('LOG: Response received. Status code: ${response.statusCode}');

      if (response.statusCode != 200) {
        print('LOG ERROR BODY: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('LOG SUCCESS: Post detail retrieved successfully (Post ID: ${data['post']['id'] ?? 'N/A'})');
        return Post.fromJson(data['post']);
      } else {
        print('LOG FAILURE: Erreur détail post. Status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('LOG FATAL EXCEPTION: Exception détail post: $e');
      return null;
    } finally {
      print('--- getPostDetail END ---');
    }
  }

  // Liker/Unliker un post
  static Future<Map<String, dynamic>?> likePost({
    required int postId,
    required int userId,
  }) async {
    print('--- likePost START ---');
    print('Parameters: {Post ID: $postId, User ID: $userId}');

    final uri = Uri.parse('${Api.baseUrl}/posts/$postId/like/');
    final body = jsonEncode({'user_id': userId});
    print('Target URL: $uri, Request Body: $body');

    try {
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('LOG: Response received. Status code: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        print('LOG SUCCESS: Post liked/unliked successfully');
        return jsonDecode(response.body);
      } else {
        print('LOG FAILURE: Erreur like post. Status: ${response.statusCode}. Body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('LOG FATAL EXCEPTION: Exception like post: $e');
      return null;
    } finally {
      print('--- likePost END ---');
    }
  }

  // Supprimer un post
  static Future<bool> deletePost(int postId) async {
    print('--- deletePost START ---');
    print('Parameters: {Post ID: $postId}');

    final uri = Uri.parse('${Api.baseUrl}/posts/$postId/delete/');
    print('Target URL: $uri');

    try {
      final response = await http.delete(uri);

      print('LOG: Response received. Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('LOG SUCCESS: Post deleted successfully');
        return true;
      } else {
        print('LOG FAILURE: Erreur suppression post. Status: ${response.statusCode}. Body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('LOG FATAL EXCEPTION: Exception suppression post: $e');
      return false;
    } finally {
      print('--- deletePost END ---');
    }
  }
}