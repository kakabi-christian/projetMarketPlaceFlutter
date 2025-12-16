import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/report_model.dart';
import 'api.dart';

class ReportService {
  static Future<Report?> createReport({
    required int userId,
    int? postId,
    int? artisanId,
    required String reason,
  }) async {
    try {
      final url = Uri.parse('${Api.baseUrl}/reports/create/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'post_id': postId,
          'artisan_id': artisanId,
          'reason': reason,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Report.fromJson(data);
      } else {
        print('Erreur création rapport: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception createReport: $e');
      return null;
    }
  }
}
