import 'package:flutter/material.dart';
import '../../services/message_service.dart';
import '../../models/message_model.dart';

class MessagesScreen extends StatefulWidget {
  final int convId;
  final int currentUserId;
  final int interlocutorId;
  // Optionnel : Passer le nom pour l'AppBar
  final String? interlocutorName; 

  const MessagesScreen({
    Key? key,
    required this.convId,
    required this.currentUserId,
    required this.interlocutorId,
    this.interlocutorName,
  }) : super(key: key);

  @override
  _MessagesScreenState createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  // Liste pour stocker et mettre à jour les messages après l'envoi
  List<Message> _messages = []; 
  
  // Contrôleur pour le champ de texte d'envoi
  final TextEditingController _textController = TextEditingController();
  
  // Future pour la requête de chargement initial
  late Future<List<Message>> _initialLoadFuture;

  @override
  void initState() {
    super.initState();
    _initialLoadFuture = _fetchMessages();
  }
  
  // Méthode pour charger les messages
  Future<List<Message>> _fetchMessages() async {
    final fetchedMessages = await MessageService.getMessages(
      widget.convId,
      widget.currentUserId,
    );
    // Mettre à jour l'état local avec les messages récupérés
    setState(() {
      _messages = fetchedMessages;
    });
    return fetchedMessages;
  }

  // Méthode pour envoyer un message
  void _handleSend() async {
    if (_textController.text.trim().isEmpty) return;

    final content = _textController.text.trim();
    _textController.clear(); // Effacer immédiatement le champ texte
    
    // Simuler un message local pour un affichage immédiat
    final tempMessage = Message(
      id: 0, // ID temporaire
      conversationId: widget.convId,
      senderId: widget.currentUserId,
      senderName: 'Moi', // Nom temporaire
      contenu: content,
      isRead: false,
      createdAt: DateTime.now(),
    );

    // Ajouter le message temporaire à la liste pour un affichage "optimiste"
    setState(() {
      _messages.insert(0, tempMessage); // Ajouter en haut pour l'affichage inversé
    });

    // Appel API pour l'envoi réel
    final sentMessage = await MessageService.sendMessage(
      convId: widget.convId,
      senderId: widget.currentUserId,
      contenu: content,
      // Passer le nom de l'expéditeur pour le modèle Message local créé dans le service
      senderName: 'Moi', 
    );
    
    // Mettre à jour ou retirer le message temporaire
    if (sentMessage != null) {
      // Remplacer le message temporaire par le message réel avec l'ID
      setState(() {
        final tempIndex = _messages.indexOf(tempMessage);
        if (tempIndex != -1) {
          // Remplace le message temporaire (ID 0) par le message réel
          _messages[tempIndex] = sentMessage;
        } else {
          // Si le message temporaire n'a pas été trouvé (course condition), on l'ajoute
          _messages.insert(0, sentMessage);
        }
      });
    } else {
      // Si l'envoi a échoué, retirer le message temporaire et informer l'utilisateur
      setState(() {
        _messages.remove(tempMessage);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Échec de l\'envoi du message.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Afficher le nom de l'interlocuteur ou un titre par défaut
        title: Text(widget.interlocutorName ?? 'Discussion'), 
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. Zone d'affichage des messages
          Expanded(
            child: FutureBuilder<List<Message>>(
              future: _initialLoadFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Erreur de chargement: ${snapshot.error}'));
                }
                
                // Utiliser la liste locale _messages qui contient les messages initiaux + les messages envoyés localement
                if (_messages.isEmpty) {
                  return const Center(
                    child: Text('Dites bonjour à votre artisan!'),
                  );
                }
                
                return ListView.builder(
                  // Affichage inversé pour que les messages les plus récents soient en bas
                  reverse: true, 
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    final isMe = message.senderId == widget.currentUserId;
                    
                    // Widget pour afficher la bulle de message
                    return MessageBubble(message: message, isMe: isMe);
                  },
                );
              },
            ),
          ),
          
          // 2. Zone de saisie du message
          _buildMessageComposer(),
        ],
      ),
    );
  }
  
  // Widget de saisie et d'envoi
  Widget _buildMessageComposer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      color: Colors.white,
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _textController,
              onSubmitted: (_) => _handleSend(),
              decoration: const InputDecoration.collapsed(
                hintText: 'Envoyer un message...',
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            color: Theme.of(context).primaryColor,
            onPressed: _handleSend,
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}


// =======================================================
// WIDGET SÉPARÉ POUR L'AFFICHAGE D'UNE BULLE DE MESSAGE
// =======================================================

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.isMe,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 


    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? Theme.of(context).primaryColor : Colors.grey[300],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: isMe ? const Radius.circular(15) : const Radius.circular(0),
            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Contenu du message
            Text(
              message.contenu,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black,
                fontSize: 16.0,
              ),
            ),
            // Heure du message
            const SizedBox(height: 4.0),
            Text(
              _formatTime(message.createdAt),
              style: TextStyle(
                color: isMe ? Colors.white70 : Colors.black54,
                fontSize: 10.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    // Formatte l'heure en HH:MM
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}