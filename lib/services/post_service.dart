// lib/services/post_service.dart

import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/post_model.dart';
import '../models/post_comment_model.dart'; 
import 'api.dart'; 

class PostService {
  static Future<Post?> createPost({
    required int artisanId,
    required String titre,
    required String description,
    required dynamic mediaFile,
    required String mediaType,
    required String filename,
  }) async {
    print('--- createPost START ---');
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/posts/create/'),
      );

      request.fields['artisan_id'] = artisanId.toString();
      request.fields['titre'] = titre;
      request.fields['description'] = description;
      request.fields['media_type'] = mediaType;

      http.MultipartFile multipartFile;

      if (kIsWeb) {
        multipartFile = http.MultipartFile.fromBytes(
          'media_url',
          mediaFile as Uint8List,
          filename: filename,
        );
      } else {
        final file = mediaFile as dynamic; 
        var stream = http.ByteStream(file.openRead());
        var length = await file.length();
        multipartFile = http.MultipartFile(
          'media_url',
          stream,
          length,
          filename: filename,
        );
      }

      request.files.add(multipartFile);
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Post.fromJson(data['post']);
      } else {
        print('Erreur création post: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception création post: $e');
      return null;
    }
  }

  static Future<List<Post>> getPosts({int page = 1, int pageSize = 10, int? artisanId}) async {
    print('--- getPosts START ---');
    String url = '${Api.baseUrl}/posts/?page=$page&page_size=$pageSize';
    if (artisanId != null) url += '&artisan_id=$artisanId';
    
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['posts'].map<Post>((postJson) => Post.fromJson(postJson)).toList();
      } else {
        print('Erreur récupération posts: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Exception récupération posts: $e');
      return [];
    }
  }

  static Future<Post?> getPostDetail(int postId) async {
    print('--- getPostDetail START ---');
    try {
      final response = await http.get(Uri.parse('${Api.baseUrl}/posts/$postId/'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Post.fromJson(data['post']);
      } else {
        print('Erreur détail post: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception détail post: $e');
      return null;
    }
  }

  static Future<bool> deletePost(int postId) async {
    print('--- deletePost START ---');
    try {
      final response = await http.delete(Uri.parse('${Api.baseUrl}/posts/$postId/delete/'));
      return response.statusCode == 200;
    } catch (e) {
      print('Exception suppression post: $e');
      return false;
    }
  }
  
  static Future<Map<String, dynamic>?> toggleLike({required int postId, required int userId}) async {
    print('--- toggleLike START ---');
    try {
      final response = await http.post(
        Uri.parse('${Api.baseUrl}/posts/$postId/like/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'likes_count': data['likes_count'], 'is_liked': data['is_liked']};
      } else {
        print('Erreur toggleLike: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception toggleLike: $e');
      return null;
    }
  }
  
  static Future<List<PostComment>> getComments(int postId) async {
    print('--- getComments START ---');
    try {
      final response = await http.get(Uri.parse('${Api.baseUrl}/posts/$postId/comments/'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List<dynamic> commentsJson = data['comments'] ?? [];
          return commentsJson.map((json) => PostComment.fromJson(json)).toList();
        } else {
          throw Exception(data['error'] ?? 'Échec récupération commentaires.');
        }
      } else {
        print('Erreur getComments: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Exception getComments: $e');
      return [];
    }
  }

  static Future<PostComment?> createComment({
    required int postId,
    required int userId,
    required String commentText,
  }) async {
    print('--- createComment START ---');
    try {
      final response = await http.post(
        Uri.parse('${Api.baseUrl}/posts/$postId/comments/create/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'commentaire': commentText}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return PostComment.fromJson(data['comment']);
      } else {
        print('Erreur création commentaire: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception création commentaire: $e');
      return null;
    }
  }


  static Future<List<Post>> getPostsByArtisan(int artisanId) async {
  print('--- getPostsByArtisan START ---');
  try {
    final response = await http.get(
      Uri.parse('${Api.baseUrl}/artisan/$artisanId/posts/'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List<dynamic> postsJson = data['posts'] ?? [];
      return postsJson.map((json) => Post.fromJson(json)).toList();
    } else {
      print('Erreur posts artisan: ${response.body}');
      return [];
    }
  } catch (e) {
    print('Exception posts artisan: $e');
    return [];
  }
}
}


