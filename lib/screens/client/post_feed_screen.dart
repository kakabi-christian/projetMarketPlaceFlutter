// lib/screens/post_feed_screen.dart
import 'package:djangomobile/models/post_model.dart';
import 'package:djangomobile/services/post_service.dart';
import 'package:djangomobile/widgets/post_media_viewer.dart';
import 'package:flutter/material.dart';

class PostFeedScreen extends StatefulWidget {
  const PostFeedScreen({Key? key}) : super(key: key);

  @override
  State<PostFeedScreen> createState() => _PostFeedScreenState();
}

class _PostFeedScreenState extends State<PostFeedScreen> {
  List<Post> _posts = [];
  int _currentPage = 1;
  final int _pageSize = 10;
  bool _isLoading = false;
  bool _hasMore = true;
  
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _isVideoUrl(String url) {
    url = url.toLowerCase();
    return url.endsWith('.mp4') || url.endsWith('.mov') || url.endsWith('.webm') || url.endsWith('.mkv');
  }

  void _onScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    
    if (currentScroll >= maxScroll * 0.8 && !_isLoading && _hasMore) {
      _loadPosts();
    }
  }

  Future<void> _loadPosts() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newPosts = await PostService.getPosts(
        page: _currentPage,
        pageSize: _pageSize,
      );

      setState(() {
        _posts.addAll(newPosts);
        _currentPage++;
        _isLoading = false;
        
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
    }
  }

  Widget _buildPostItem(Post post) {
    final bool isVideo = post.mediaUrl != null ? _isVideoUrl(post.mediaUrl!) : false;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text('${post.artisan?.prenom ?? 'Artisan'} ${post.artisan?.nom ?? 'Inconnu'}'),
            subtitle: Text(post.createdAt.toString().split(' ')[0]),
            trailing: post.artisan?.isVerified == true 
                      ? const Icon(Icons.verified, color: Colors.blue) 
                      : null,
          ),
          
          if (post.mediaUrl != null) 
            PostMediaViewer(
              mediaUrl: post.mediaUrl!,
              isVideo: isVideo,
            ),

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fil d\'actualité des Artisans'),
      ),
      body: _posts.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              controller: _scrollController,
              itemCount: _posts.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < _posts.length) {
                  return _buildPostItem(_posts[index]);
                } else {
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