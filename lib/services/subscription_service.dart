import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api.dart';

class SubscriptionService {
  static Future<bool?> toggleSubscription({
    required int subscriberId,
    required int artisanId,
  }) async {
    print('--- toggleSubscription START ---');
    print('Subscriber ID: $subscriberId, Artisan ID: $artisanId');

    try {
      final url = Uri.parse('${Api.baseUrl}/subscriptions/toggle/');
      print('URL: $url');

      final body = jsonEncode({
        'subscriber_id': subscriberId,
        'artisan_id': artisanId,
      });
      print('Request body: $body');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Subscription toggled successfully: ${data['is_subscribed']}');
        return data['is_subscribed'] as bool?;
      } else {
        print('Erreur toggle subscription: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception toggleSubscription: $e');
      return null;
    } finally {
      print('--- toggleSubscription END ---');
    }
  }
}
