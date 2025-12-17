import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'api.dart';

class CommentService {
  /// Créer un nouveau commentaire
  static Future<bool> createComment({
    required int postId,
    required int userId,
    required String commentaire,
  }) async {
    debugPrint('--- createComment START ---');
    debugPrint('postId: $postId, userId: $userId');
    debugPrint('commentaire: $commentaire');
    
    try {
      final url = Uri.parse('${Api.baseUrl}/posts/$postId/comments/create/');
      
      final body = jsonEncode({
        'user_id': userId,
        'commentaire': commentaire,
      });
      
      debugPrint('📤 URL: $url');
      debugPrint('📤 Body: $body');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      debugPrint('📥 Status: ${response.statusCode}');
      debugPrint('📥 Response: ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        debugPrint('✅ Commentaire créé avec succès');
        return data['success'] == true;
      } else {
        debugPrint('❌ Erreur ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Exception createComment: $e');
      debugPrint('Stack trace: $stackTrace');
      return false;
    }
  }

  /// Récupérer la liste des commentaires d'un post
  static Future<List<Map<String, dynamic>>> getComments(int postId) async {
    debugPrint('--- getComments START ---');
    debugPrint('postId: $postId');
    
    try {
      final url = Uri.parse('${Api.baseUrl}/posts/$postId/comments/');
      debugPrint('📤 URL: $url');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      debugPrint('📥 Status: ${response.statusCode}');
      debugPrint('📥 Response: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['comments'] ?? [];
        
        debugPrint('✅ ${list.length} commentaires récupérés');
        
        // Validation des données
        final validComments = <Map<String, dynamic>>[];
        for (var comment in list) {
          if (comment is Map<String, dynamic>) {
            // Vérifier que post_id existe
            if (comment['post_id'] == null) {
              debugPrint('⚠️ post_id manquant, ajout depuis URL: $postId');
              comment['post_id'] = postId;
            }
            validComments.add(comment);
          }
        }
        
        return validComments;
      } else {
        debugPrint('❌ Erreur getComments: ${response.body}');
        return [];
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Exception getComments: $e');
      debugPrint('Stack trace: $stackTrace');
      return [];
    }
  }

  /// Supprimer un commentaire
  static Future<bool> deleteComment({
    required int postId,
    required int commentId,
    required int userId,
  }) async {
    debugPrint('--- deleteComment START ---');
    debugPrint('postId: $postId, commentId: $commentId, userId: $userId');
    
    try {
      final url = Uri.parse('${Api.baseUrl}/posts/$postId/comments/$commentId/delete/');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'user_id': userId}),
      );

      debugPrint('📥 Status: ${response.statusCode}');
      debugPrint('📥 Response: ${response.body}');

      if (response.statusCode == 200) {
        debugPrint('✅ Commentaire supprimé avec succès');
        return true;
      } else {
        debugPrint('❌ Erreur lors de la suppression');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Exception deleteComment: $e');
      debugPrint('Stack trace: $stackTrace');
      return false;
    }
  }
}