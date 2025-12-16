import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message_model.dart';
import 'api.dart';

class MessageService {
  
  // ================== Récupérer les messages ==================
  static Future<List<Message>> getMessages(int convId, int userId) async {
    final timestamp = DateTime.now();
    print('⏱ [$timestamp] Début getMessages pour convId=$convId, userId=$userId');

    try {
      final url = Uri.parse(
        '${Api.baseUrl}/conversations/$convId/messages/?user_id=$userId',
      );
      print('🔗 URL GET: $url');

      final response = await http.get(url);
      print('📬 Requête GET envoyée. Statut: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Messages de conversation $convId reçus.');
        final data = jsonDecode(response.body);
        print('📄 Data brute reçue: $data');

        final List list = data['messages'] ?? [];
        print('📊 Nombre de messages reçus: ${list.length}');

        final messages = list.map((e) => Message.fromJson(e)).toList();
        print('🛠 Messages transformés en objets Message.');
        return messages;
      } else {
        print('❌ Erreur récupération messages (Code ${response.statusCode}): ${response.body}');
        return [];
      }
    } catch (e, stacktrace) {
      print('🔥 Exception getMessages: $e');
      print('📝 Stacktrace: $stacktrace');
      return [];
    } finally {
      print('⏱ [$timestamp] Fin getMessages');
    }
  }
  
  // ================== Envoyer un message ==================
  static Future<Message?> sendMessage({
    required int convId,
    required int senderId,
    required String contenu,
    String? senderName, 
  }) async {
    final timestamp = DateTime.now();
    print('⏱ [$timestamp] Début sendMessage pour convId=$convId, senderId=$senderId');

    try {
      final url = Uri.parse('${Api.baseUrl}/conversations/$convId/send/');
      print('🔗 URL POST: $url');
      print('✉️ Payload: {sender_id: $senderId, contenu: $contenu}');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'sender_id': senderId, 'contenu': contenu}),
      );

      print('📬 Requête POST envoyée. Statut: ${response.statusCode}');
      print('📄 Réponse brute: ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('✅ Message envoyé avec succès. ID message: ${data['message_id']}');

        final message = Message(
          id: data['message_id'] ?? 0,
          conversationId: convId,
          senderId: senderId,
          senderName: senderName ?? 'Moi',
          contenu: contenu,
          isRead: false,
          createdAt: DateTime.now(),
        );
        print('🛠 Message construit localement: $message');
        return message;
      } else {
        print('❌ Erreur envoi message (Code ${response.statusCode}): ${response.body}');
        return null;
      }
    } catch (e, stacktrace) {
      print('🔥 Exception sendMessage: $e');
      print('📝 Stacktrace: $stacktrace');
      return null;
    } finally {
      print('⏱ [$timestamp] Fin sendMessage');
    }
  }
}
