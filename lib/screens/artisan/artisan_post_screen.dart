import 'package:flutter/material.dart';
import '../../models/post_model.dart';
import '../../models/user_model.dart';
import '../../services/post_service.dart';
import '../../widgets/post_media_viewer.dart'; // Assurez-vous que le chemin est correct
import 'create_post_screen.dart';

class ArtisanPostsScreen extends StatefulWidget {
  final User user;
  final int artisanId;

  const ArtisanPostsScreen({
    Key? key,
    required this.user,
    required this.artisanId,
  }) : super(key: key);

  @override
  State<ArtisanPostsScreen> createState() => _ArtisanPostsScreenState();
}

class _ArtisanPostsScreenState extends State<ArtisanPostsScreen> {
  late Future<List<Post>> _postsFuture;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  void _loadPosts() {
    setState(() {
      _postsFuture = PostService.getPosts(artisanId: widget.artisanId);
    });
  }

  Future<void> _navigateToCreatePost() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePostScreen(
          user: widget.user,
          artisanId: widget.artisanId,
        ),
      ),
    );

    if (result == true) {
      _loadPosts();
    }
  }

  Future<void> _deletePost(int postId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le post'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce post ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isDeleting = true);
      final success = await PostService.deletePost(postId);
      setState(() => _isDeleting = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post supprimé avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        _loadPosts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la suppression'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: FutureBuilder<List<Post>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text('Erreur de chargement', 
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          final posts = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async { _loadPosts(); await _postsFuture; },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                return PostCard(
                  post: posts[index],
                  onDelete: () => _deletePost(posts[index].id),
                  isDeleting: _isDeleting,
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToCreatePost,
        backgroundColor: const Color(0xFF10B981),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nouveau post', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.post_add, size: 80, color: Colors.grey[300]),
          const Text("Aucune publication", 
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _navigateToCreatePost, child: const Text('Créer un post')),
        ],
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onDelete;
  final bool isDeleting;

  const PostCard({
    Key? key,
    required this.post,
    required this.onDelete,
    required this.isDeleting,
  }) : super(key: key);

  // Logique pour détecter si l'URL est une vidéo
  bool _isVideoUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.endsWith('.mp4') || 
           lowerUrl.endsWith('.mov') || 
           lowerUrl.endsWith('.webm') || 
           lowerUrl.endsWith('.mkv');
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMedia = post.mediaUrl != null && post.mediaUrl!.isNotEmpty;
    final bool isVideo = hasMedia ? _isVideoUrl(post.mediaUrl!) : false;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      clipBehavior: Clip.antiAlias, // Important pour que les médias respectent les bords arrondis
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- AFFICHAGE MÉDIA (IMAGE OU VIDÉO) ---
          if (hasMedia)
            SizedBox(
              width: double.infinity,
              height: 250,
              child: PostMediaViewer(
                mediaUrl: post.mediaUrl!,
                isVideo: isVideo,
              ),
            ),

          // --- CONTENU TEXTE ---
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.titre,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                if (post.description.isNotEmpty)
                  Text(
                    post.description,
                    style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 12),

                // --- ACTIONS ET STATS ---
                Row(
                  children: [
                    Icon(Icons.favorite, size: 18, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('${post.likesCount}', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(width: 16),
                    Icon(Icons.comment, size: 18, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('${post.commentsCount}', style: TextStyle(color: Colors.grey[600])),
                    const Spacer(),
                    IconButton(
                      onPressed: isDeleting ? null : onDelete,
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}