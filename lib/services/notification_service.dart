import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/notification_model.dart';
import 'api.dart';

class NotificationService {
  static Future<List<AppNotification>> getNotifications(int userId) async {
    try {
      final uri = Uri.parse('${Api.baseUrl}/notifications/?user_id=$userId');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final List items = data is List ? data : (data['notifications'] ?? []);
        return items.map((e) => AppNotification.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> markAsRead(int notificationId) async {
    try {
      final uri = Uri.parse(
        '${Api.baseUrl}/notifications/$notificationId/read/',
      );
      final res = await http.post(uri);
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) {
      return false;
    }
  }
}
