import 'package:flutter/material.dart';
import '../../services/conversation_service.dart';
// ⚠️ Correction d'import : On doit utiliser le modèle adapté à la liste
// Je suppose que Conversation est renommé ConversationListItem dans ce fichier
import '../../models/conversation_model.dart'; 
import 'messages_screen.dart'; 

// Renommez la classe Conversation en ConversationListItem dans le fichier conversation_model.dart
// pour que cela fonctionne.
typedef ConversationType = ConversationListItem;


class ConversationsScreen extends StatefulWidget {
  final int currentUserId;
  const ConversationsScreen({Key? key, required this.currentUserId})
    : super(key: key);

  @override
  _ConversationsScreenState createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  // Le futur doit utiliser le modèle ConversationListItem pour correspondre à l'API
  late Future<List<ConversationType>> _future;

  @override
  void initState() {
    super.initState();
    // Le service doit retourner List<ConversationListItem>
    _future = ConversationService.getConversations(widget.currentUserId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conversations')),
      // Le FutureBuilder utilise le type ConversationListItem
      body: FutureBuilder<List<ConversationType>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // Affiche l'erreur complète pour le débogage
            return Center(child: Text('Erreur: ${snapshot.error}')); 
          }
          final conversations = snapshot.data ?? [];
          if (conversations.isEmpty) {
            return const Center(
              child: Text('Aucune conversation pour l\'instant'),
            );
          }
          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final conv = conversations[index];
              
              // ⚠️ Correction : On utilise le nom de l'interlocuteur directement
              final interlocutorName = conv.interlocuteurNom;
              
              // ⚠️ Correction : On utilise le nombre de messages non lus
              final unreadCount = conv.unreadCount;

              return ListTile(
                // Affichage du nom de l'interlocuteur
                title: Text(interlocutorName), 
                // Affichage du dernier message
                subtitle: Text(conv.lastMessage), 
                // Affiche la date de la dernière mise à jour
                trailing: Row( 
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Affichage du compteur de messages non lus (si > 0)
                    if (unreadCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.red,
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    // Date de mise à jour
                    Text('${conv.updatedAt.toLocal()}'.split(' ').first), 
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      // Passe l'ID de la conversation et l'ID de l'utilisateur courant à l'écran de messages
                      builder: (_) => MessagesScreen(
                        convId: conv.id,
                        currentUserId: widget.currentUserId,
                        interlocutorId: conv.interlocuteurId, // Ajout de l'ID de l'interlocuteur si MessagesScreen en a besoin
                      ),
                    ),
                  ).then((_) {
                    // Actualiser la liste après le retour de l'écran de messages
                    setState(() {
                      _future = ConversationService.getConversations(widget.currentUserId);
                    });
                  });
                },
              );
            },
          );
        },
      ),
    );
  }
}