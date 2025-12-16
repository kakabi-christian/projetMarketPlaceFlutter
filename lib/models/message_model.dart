class Message {
  final int id;
  final int conversationId;
  final int senderId;
  final String senderName; // 👈 AJOUTÉ
  final String contenu;
  final bool isRead;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName, // 👈 AJOUTÉ
    required this.contenu,
    required this.isRead,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    // Gestion des clés alternatives (conversation_id, conversation, sender_id, sender)
    final convId = json['conversation_id'] ?? json['conversation'];
    final senderId = json['sender_id'] ?? json['sender'];
    
    return Message(
      id: json['id'] as int,
      // On convertit l'ID à int de manière sécurisée
      conversationId: convId is int ? convId : int.tryParse(convId.toString()) ?? 0,
      senderId: senderId is int ? senderId : int.tryParse(senderId.toString()) ?? 0,
      
      senderName: json['sender_name'] ?? 'Inconnu', // 👈 AJOUTÉ
      
      contenu: json['contenu'] ?? json['content'] ?? '',
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'conversation_id': conversationId,
    'sender_id': senderId,
    // Note : sender_name n'est pas envoyé au backend
    'contenu': contenu,
    'is_read': isRead,
    'created_at': createdAt.toIso8601String(),
  };
}