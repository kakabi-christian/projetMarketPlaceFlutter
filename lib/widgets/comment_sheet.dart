// lib/widgets/comment_sheet.dart

import 'package:flutter/material.dart';
import '../services/post_service.dart'; 
import '../models/post_comment_model.dart'; 

class CommentSheet extends StatefulWidget {
  final int postId;
  // ID de l'utilisateur connecté, nécessaire pour envoyer un commentaire
  final int currentUserId; 

  const CommentSheet({
    Key? key, 
    required this.postId, 
    required this.currentUserId,
  }) : super(key: key);

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final TextEditingController _commentController = TextEditingController();
  List<PostComment> _comments = [];
  bool _isLoading = true;
  String _currentUserName = 'Vous'; // Nom par défaut

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }
  
  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // Fonction pour charger les commentaires depuis l'API
  Future<void> _fetchComments() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final comments = await PostService.getComments(widget.postId);
      if (mounted) {
        setState(() {
          // Affiche le plus récent en haut
          _comments = comments.reversed.toList(); 
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Erreur de chargement des commentaires: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erreur: Impossible de charger les commentaires.')),
        );
      }
    }
  }

  // Fonction pour envoyer un nouveau commentaire
  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    _commentController.clear();
    FocusScope.of(context).unfocus(); // Cacher le clavier

    try {
      // 1. OPTIMISTIC UPDATE : Ajouter un commentaire temporaire
      final tempComment = PostComment(
        id: -1, 
        postId: widget.postId, // ⬅️ CORRECTION APPLIQUÉE ICI
        userId: widget.currentUserId,
        userName: '$_currentUserName (Envoi...)', 
        commentaire: text,
        createdAt: DateTime.now(),
      );

      setState(() {
        _comments.insert(0, tempComment); // Ajouter en haut de la liste
      });
      
      // 2. Appeler l'API
      final resultComment = await PostService.createComment(
          postId: widget.postId, 
          userId: widget.currentUserId, 
          commentText: text
      );
      
      // 3. Mettre à jour avec les données réelles du serveur
      if (mounted && resultComment != null) {
          setState(() {
            final index = _comments.indexWhere((c) => c.id == -1);
            if (index != -1) {
                _comments[index] = resultComment; 
            }
          });
      } else if (mounted) {
          throw Exception('Échec de l\'envoi du commentaire.');
      }

    } catch (e) {
      print('Erreur d\'envoi du commentaire: $e');
      if (mounted) {
          // En cas d'échec, supprimer le commentaire temporaire
          setState(() {
            _comments.removeWhere((c) => c.id == -1);
          });
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Erreur: Échec de l\'envoi.')),
          );
      }
    }
  }

  // Formatage simple de la date/heure
  String _formatDate(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} ${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    final double sheetHeight = MediaQuery.of(context).size.height * 0.8;

    return Container(
      height: sheetHeight,
      padding: EdgeInsets.only(
        // Utilise viewInsets.bottom pour compenser le clavier
        bottom: MediaQuery.of(context).viewInsets.bottom, 
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Commentaires', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const Divider(height: 1),
          // Liste des commentaires
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _comments.isEmpty
                    ? const Center(child: Text('Aucun commentaire pour le moment.'))
                    : ListView.builder(
                        itemCount: _comments.length,
                        itemBuilder: (context, index) {
                          final comment = _comments[index];
                          return ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.person)),
                            title: Text(
                              comment.userName, 
                              style: const TextStyle(fontWeight: FontWeight.bold)
                            ),
                            subtitle: Text(comment.commentaire),
                            trailing: Text(
                                _formatDate(comment.createdAt),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          );
                        },
                      ),
          ),
          const Divider(height: 1),
          // Zone de saisie du commentaire
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      hintText: 'Ajouter un commentaire...',
                      border: InputBorder.none,
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendComment(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: _sendComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}