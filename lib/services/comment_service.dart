import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api.dart';

class CommentService {
  static Future<bool> createComment({
    required int postId,
    required int userId,
    required String commentaire,
  }) async {
    try {
      final url = Uri.parse('${Api.baseUrl}/posts/$postId/comments/create/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'commentaire': commentaire}),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Exception createComment: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getComments(int postId) async {
    try {
      final url = Uri.parse('${Api.baseUrl}/posts/$postId/comments/');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['comments'] ?? [];
        return List<Map<String, dynamic>>.from(list);
      } else {
        print('Erreur getComments: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Exception getComments: $e');
      return [];
    }
  }
}
