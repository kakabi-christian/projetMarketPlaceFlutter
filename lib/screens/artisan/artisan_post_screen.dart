// lib/screens/artisan/artisan_posts_screen.dart

import 'package:flutter/material.dart';
import '../../models/post_model.dart';
import '../../models/user_model.dart';
import '../../services/post_service.dart';
import '../../widgets/post_media_viewer.dart';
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
        title: const Text('Supprimer la publication'),
        content: const Text('Voulez-vous vraiment supprimer cette réalisation ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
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
      
      if (mounted) {
        setState(() => _isDeleting = false);
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Publication supprimée'), backgroundColor: Colors.green),
          );
          _loadPosts();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erreur de suppression'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Mes Réalisations', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<Post>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.blue));
          }
          if (snapshot.hasError) return Center(child: Text('Erreur : ${snapshot.error}'));

          final posts = snapshot.data ?? [];
          if (posts.isEmpty) return _buildEmptyState();

          return RefreshIndicator(
            onRefresh: () async { _loadPosts(); await _postsFuture; },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: posts.length,
              itemBuilder: (context, index) => PostCard(
                post: posts[index],
                onDelete: () => _deletePost(posts[index].id),
                isDeleting: _isDeleting,
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToCreatePost,
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add_photo_alternate_outlined, color: Colors.white),
        label: const Text('Ajouter un travail', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.camera_alt_outlined, size: 70, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("Aucune publication trouvée", style: TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _navigateToCreatePost, child: const Text('Créer mon premier post')),
        ],
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onDelete;
  final bool isDeleting;

  const PostCard({Key? key, required this.post, required this.onDelete, required this.isDeleting}) : super(key: key);

  bool _isVideoUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.endsWith('.mp4') || lowerUrl.endsWith('.mov') || lowerUrl.endsWith('.webm');
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMedia = post.mediaUrl != null && post.mediaUrl!.isNotEmpty;
    final bool isVideo = hasMedia ? _isVideoUrl(post.mediaUrl!) : false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(post.titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Text(post.createdAt.toString().split(' ')[0]),
            trailing: IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
              onPressed: isDeleting ? null : onDelete,
            ),
          ),
          
          // --- FIX APPLIQUÉ ICI : Ajout d'une hauteur fixe ou contrainte ---
          if (hasMedia)
            SizedBox(
              height: 280, // Fixe la hauteur pour éviter l'erreur "Infinite Height"
              width: double.infinity,
              child: ClipRRect(
                child: PostMediaViewer(mediaUrl: post.mediaUrl!, isVideo: isVideo),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.description.isNotEmpty)
                  Text(post.description, style: TextStyle(color: Colors.grey[800], height: 1.3)),
                const Divider(height: 24),
                Row(
                  children: [
                    _statItem(Icons.favorite, '${post.likesCount}', Colors.redAccent),
                    const SizedBox(width: 20),
                    _statItem(Icons.mode_comment_outlined, '${post.commentsCount}', Colors.blueAccent),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color.withOpacity(0.7)),
        const SizedBox(width: 5),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
      ],
    );
  }
}