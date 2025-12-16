import 'dart:convert';
import 'package:http/http.dart' as http;
// NOTE : Assurez-vous que ce fichier contient la classe ConversationListItem
import '../models/conversation_model.dart'; 
import 'api.dart';

// Nous utilisons ConversationListItem pour la liste des conversations
class ConversationService {
  
  // ================== Récupérer la liste des conversations ==================
  static Future<List<ConversationListItem>> getConversations(int userId) async {
    try {
      final url = Uri.parse('${Api.baseUrl}/conversations/$userId/');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        // Ajout d'un log pour le débogage réussi
        print('✅ Liste des conversations reçue (Code 200).');
        
        final data = jsonDecode(response.body);
        
        // La vue Django renvoie {'success': true, 'conversations': conv_data}
        final List list = data['conversations'] ?? [];
        
        // Mappage vers le modèle ConversationListItem (qui contient interlocuteurId, interlocuteurNom, unreadCount)
        return list.map((e) => ConversationListItem.fromJson(e)).toList();
      } else {
        // Log détaillé en cas d'erreur API
        print('❌ Erreur récupération conversations (Code ${response.statusCode}): ${response.body}');
        return [];
      }
    } catch (e) {
      // Log détaillé en cas d'exception réseau/parse
      print('🔥 Exception getConversations (Réseau/Parse): $e');
      return [];
    }
  }

  // ================== Créer ou obtenir une conversation existante ==================
  static Future<int?> createOrGetConversation({
    required int user1Id,
    required int user2Id,
  }) async {
    try {
      final url = Uri.parse('${Api.baseUrl}/conversations/detail_or_create/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user1_id': user1Id, 'user2_id': user2Id}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // La vue Django renvoie 'conversation_id'
        final convId = data['conversation_id'];
        
        if (convId != null) {
          print('✅ Conversation trouvée/créée, ID: $convId');
          return convId as int;
        } else {
          print('❌ Conversation ID non trouvé dans la réponse 200: ${response.body}');
          return null;
        }
      } else {
        // Log détaillé en cas d'erreur API
        print('❌ Erreur create conversation (Code ${response.statusCode}): ${response.body}');
        return null;
      }
    } catch (e) {
      // Log détaillé en cas d'exception réseau/parse
      print('🔥 Exception createOrGetConversation (Réseau/Parse): $e');
      return null;
    }
  }
  static Future<List<ConversationListItem>> getArtisanConversations(int artisanId) async {
  try {
    print('🚀 Début de la récupération des conversations pour artisanId: $artisanId');

    // 🎯 NOUVELLE URL : Pointez vers la route Artisan dans le backend
    final url = Uri.parse('${Api.baseUrl}/artisan/conversations/$artisanId/');
    print('🔗 URL construite: $url');

    final response = await http.get(url);
    print('📡 Requête GET envoyée...');

    if (response.statusCode == 200) {
      print('✅ Réponse reçue avec succès (Code 200)');

      final data = jsonDecode(response.body);
      print('📄 Corps de la réponse décodé: $data');

      final List list = data['conversations'] ?? [];
      print('📑 Nombre de conversations reçues: ${list.length}');

      // Mappage vers le modèle ConversationListItem
      final conversations = list.map((e) => ConversationListItem.fromJson(e)).toList();
      print('🛠️ Mappage terminé, nombre d\'objets ConversationListItem: ${conversations.length}');

      return conversations;
    } else {
      print('❌ Erreur récupération conversations (Artisan) '
          '(Code ${response.statusCode}): ${response.body}');
      return [];
    }
  } catch (e) {
    print('🔥 Exception getArtisanConversations (Réseau/Parse): $e');
    return [];
  } finally {
    print('🔚 Fin de la fonction getArtisanConversations');
  }
}

}