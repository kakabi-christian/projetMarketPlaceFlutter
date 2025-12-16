// lib/models/conversation_list_item.dart (ou conversation_model.dart)

class ConversationListItem {
  final int id;
  final int interlocuteurId;
  final String interlocuteurNom;
  final String lastMessage;
  final DateTime updatedAt;
  final int unreadCount;

  ConversationListItem({
    required this.id,
    required this.interlocuteurId,
    required this.interlocuteurNom,
    required this.lastMessage,
    required this.updatedAt,
    required this.unreadCount,
  });

  factory ConversationListItem.fromJson(Map<String, dynamic> json) {
    // Sécurité supplémentaire sur l'ID de l'interlocuteur
    final interlocuteurId = json['interlocuteur_id'];
    
    return ConversationListItem(
      id: json['id'] as int,
      interlocuteurId: (interlocuteurId is String) 
          ? int.tryParse(interlocuteurId) ?? 0 
          : interlocuteurId as int,
      interlocuteurNom: json['interlocuteur_nom'] ?? 'Utilisateur inconnu',
      lastMessage: json['last_message'] ?? '',
      updatedAt: DateTime.parse(json['updated_at']),
      unreadCount: json['unread_count'] as int,
    );
  }
}