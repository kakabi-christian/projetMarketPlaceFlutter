//src/lib/client/post_feed_screen.dart
// lib/screens/post_feed_screen.dart
import 'package:djangomobile/models/post_model.dart';
import 'package:djangomobile/services/post_service.dart';
import 'package:flutter/material.dart';

class PostFeedScreen extends StatefulWidget {
  const PostFeedScreen({Key? key}) : super(key: key);

  @override
  State<PostFeedScreen> createState() => _PostFeedScreenState();
}

class _PostFeedScreenState extends State<PostFeedScreen> {
  // Liste des posts affichés
  List<Post> _posts = [];
  // Gestion de la pagination
  int _currentPage = 1;
  final int _pageSize = 10; // Doit correspondre à la valeur par défaut dans Django
  bool _isLoading = false;
  bool _hasMore = true;
  
  // Contrôleur pour écouter le défilement
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // 1. Charger la première page
    _loadPosts();
    // 2. Écouter le défilement de l'utilisateur
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ============== LOGIQUE DE SCROLL INFINI ==============

  void _onScroll() {
    // Vérifie si l'utilisateur est arrivé près de la fin de la liste
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    
    // Si la position actuelle est proche de la fin (ex: à moins de 200 pixels)
    // ET qu'un chargement n'est pas déjà en cours
    // ET qu'il reste encore des posts à charger
    if (currentScroll >= maxScroll * 0.8 && !_isLoading && _hasMore) {
      _loadPosts();
    }
  }

  Future<void> _loadPosts() async {
    if (_isLoading || !_hasMore) return; // Ne rien faire si déjà en cours ou s'il n'y a plus de posts

    setState(() {
      _isLoading = true; // Début du chargement
    });

    try {
      // Appel à votre service qui utilise la pagination
      final newPosts = await PostService.getPosts(
        page: _currentPage,
        pageSize: _pageSize,
      );

      setState(() {
        _posts.addAll(newPosts); // Ajouter les nouveaux posts
        _currentPage++; // Préparer la prochaine page
        _isLoading = false; // Fin du chargement
        
        // S'il y a moins de posts que la taille de la page, c'est la dernière page
        if (newPosts.length < _pageSize) {
          _hasMore = false;
        }
      });
      
      print('LOG: Posts chargés. Page: ${_currentPage - 1}, Nouveaux posts: ${newPosts.length}, Total: ${_posts.length}');

    } catch (e) {
      print('Erreur lors du chargement des posts: $e');
      setState(() {
        _isLoading = false;
      });
      // Afficher une erreur ou un SnackBar ici si vous le souhaitez
    }
  }

  // ============== WIDGETS D'AFFICHAGE ==============
  
  // Widget de construction du post
  Widget _buildPostItem(Post post) {
    // Ceci est un exemple simple, adaptez-le à votre design
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête du post (Artisan info)
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)), // Remplacer par la photo de profil de l'artisan
            title: Text('${post.artisan?.prenom ?? 'Artisan'} ${post.artisan?.nom ?? 'Inconnu'}'),
            subtitle: Text(post.createdAt.toString().split(' ')[0]),
            trailing: post.artisan?.isVerified == true 
                      ? const Icon(Icons.verified, color: Colors.blue) 
                      : null,
          ),
          
          // Média (Image/Vidéo)
          if (post.mediaUrl != null) 
            Image.network(
              post.mediaUrl!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 250,
              errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image)),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
            ),

          // Titre et Description
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.titre,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(post.description),
              ],
            ),
          ),
          
          // Actions (Likes/Commentaires)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              TextButton.icon(
                onPressed: () { /* Logique de like */ },
                icon: const Icon(Icons.favorite_border),
                label: Text('${post.likesCount} Likes'),
              ),
              TextButton.icon(
                onPressed: () { /* Logique de commentaire */ },
                icon: const Icon(Icons.comment),
                label: Text('${post.commentsCount} Commentaires'),
              ),
            ],
          ),
          const Divider(),
        ],
      ),
    );
  }

  // ============== SCAFFOLD PRINCIPAL ==============

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fil d\'actualité des Artisans'),
      ),
      body: _posts.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator()) // Premier chargement
          : ListView.builder(
              controller: _scrollController,
              itemCount: _posts.length + (_hasMore ? 1 : 0), // +1 pour l'indicateur de chargement
              itemBuilder: (context, index) {
                if (index < _posts.length) {
                  // Afficher un post
                  return _buildPostItem(_posts[index]);
                } else {
                  // Afficher l'indicateur de chargement en bas de la liste
                  return const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              },
            ),
    );
  }
}