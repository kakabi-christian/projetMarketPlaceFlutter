import 'package:djangomobile/models/post_model.dart';
import 'package:djangomobile/screens/client/messages_screen.dart';
import 'package:djangomobile/services/post_service.dart';
import 'package:djangomobile/services/conversation_service.dart';
import 'package:djangomobile/widgets/post_media_viewer.dart';
import 'package:flutter/material.dart';
import 'package:djangomobile/widgets/comment_sheet.dart';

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
  
  // TODO : Récupérer dynamiquement via un Provider ou service Auth
  final int _currentUserId = 1;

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

  // ================== LOGIQUE DE MESSAGERIE ==================
  Future<void> _handleContactArtisan(Post post) async {
    debugPrint('--- Tentative de contact ---');
    debugPrint('Current User ID: $_currentUserId');
    debugPrint('Artisan ID: ${post.artisan?.id}');
    debugPrint('Target User ID: ${post.artisan?.userId}');

    if (post.artisan == null || post.artisan!.userId == 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Données de l'artisan incomplètes. Impossible d'ouvrir la discussion."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (post.artisan!.userId == _currentUserId) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vous ne pouvez pas démarrer une discussion avec vous-même.")),
      );
      return;
    }

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final convId = await ConversationService.createOrGetConversation(
        user1Id: _currentUserId,
        user2Id: post.artisan!.userId,
      );

      if (!mounted) return;
      Navigator.pop(context);

      if (convId != null) {
        final String displayName = post.artisan!.prenom.isNotEmpty || post.artisan!.nom.isNotEmpty
            ? "${post.artisan!.prenom} ${post.artisan!.nom}".trim()
            : "Artisan #${post.artisan!.id}";

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MessagesScreen1(
              convId: convId,
              currentUserId: _currentUserId,
              interlocutorId: post.artisan!.userId,
              interlocutorName: displayName,
            ),
          ),
        );
      } else {
        throw Exception("ID de conversation nul");
      }
    } catch (e) {
      debugPrint('❌ Erreur contact artisan: $e');
      if (mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur de connexion : $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ================== LOGIQUE DU FLUX ==================

  bool _isVideoUrl(String url) {
    url = url.toLowerCase();
    return url.endsWith('.mp4') || url.endsWith('.mov') || url.endsWith('.webm') || url.endsWith('.mkv');
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.8 &&
        !_isLoading && _hasMore) {
      _loadPosts();
    }
  }

  Future<void> _loadPosts() async {
    if (_isLoading || !_hasMore) return;
    
    setState(() => _isLoading = true);

    try {
      debugPrint('📥 Chargement des posts - Page: $_currentPage');
      final newPosts = await PostService.getPosts(page: _currentPage, pageSize: _pageSize);
      
      if (!mounted) return;
      
      setState(() {
        _posts.addAll(newPosts);
        _currentPage++;
        _isLoading = false;
        if (newPosts.length < _pageSize) _hasMore = false;
      });
      
      debugPrint('✅ ${newPosts.length} posts chargés');
    } catch (e) {
      debugPrint('❌ Erreur chargement posts: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleLikeToggle(Post post) async {
    try {
      debugPrint('👍 Toggle like pour post ${post.id}');
      final result = await PostService.toggleLike(postId: post.id, userId: _currentUserId);
      
      if (result != null && mounted) {
        setState(() {
          final index = _posts.indexWhere((p) => p.id == post.id);
          if (index != -1) {
            _posts[index] = _posts[index].copyWith(
              likesCount: result['likes_count'],
              isLiked: result['is_liked'],
            );
          }
        });
        debugPrint('✅ Like mis à jour: ${result['likes_count']} likes');
      }
    } catch (e) {
      debugPrint('❌ Erreur Like: $e');
    }
  }

  void _showCommentsModal(Post post) {
    debugPrint('💬 Ouverture des commentaires pour post ${post.id}');
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CommentSheet(
        postId: post.id,
        currentUserId: _currentUserId,
      ),
    ).then((_) {
      debugPrint('🔄 Modal fermé, rechargement du compteur de commentaires');
      _reloadPostCommentCount(post.id);
    });
  }

  Future<void> _reloadPostCommentCount(int postId) async {
    try {
      debugPrint('🔄 Rechargement du compteur pour post $postId');
      final updatedPost = await PostService.getPostDetail(postId);
      
      if (updatedPost != null && mounted) {
        setState(() {
          final index = _posts.indexWhere((p) => p.id == postId);
          if (index != -1) {
            _posts[index] = _posts[index].copyWith(
              commentsCount: updatedPost.commentsCount,
            );
            debugPrint('✅ Compteur mis à jour: ${updatedPost.commentsCount} commentaires');
          }
        });
      }
    } catch (e) {
      debugPrint('❌ Erreur rechargement compteur: $e');
    }
  }

  Widget _buildPostItem(Post post) {
    final bool isVideo = post.mediaUrl != null ? _isVideoUrl(post.mediaUrl!) : false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec bouton Contacter
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 12.0, 12.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.blue.shade100,
                  child: const Icon(Icons.person, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${post.artisan?.prenom ?? ""} ${post.artisan?.nom ?? ""}'.trim(),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (post.artisan?.isVerified == true) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.verified, color: Colors.blue[600], size: 18),
                          ],
                        ],
                      ),
                      Text(
                        post.createdAt.toString().split(' ')[0],
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _handleContactArtisan(post),
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text("Contacter"),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blueAccent,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),

          // Contenu Texte
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.titre,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                const SizedBox(height: 6),
                Text(
                  post.description,
                  style: TextStyle(fontSize: 15, color: Colors.grey[800]),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Média (Image ou Vidéo)
          if (post.mediaUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
              child: SizedBox(
                width: double.infinity,
                height: 300,
                child: PostMediaViewer(mediaUrl: post.mediaUrl!, isVideo: isVideo),
              ),
            ),

          // Barre d'actions (Like / Comment)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                _actionButton(
                  icon: post.isLiked ? Icons.favorite : Icons.favorite_border,
                  label: '${post.likesCount}',
                  color: post.isLiked ? Colors.red : Colors.grey[700]!,
                  onTap: () => _handleLikeToggle(post),
                ),
                _actionButton(
                  icon: Icons.mode_comment_outlined,
                  label: '${post.commentsCount}',
                  color: Colors.grey[700]!,
                  onTap: () => _showCommentsModal(post),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Fil d\'actualité',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: _posts.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                debugPrint('🔄 Pull to refresh déclenché');
                setState(() {
                  _posts.clear();
                  _currentPage = 1;
                  _hasMore = true;
                });
                await _loadPosts();
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _posts.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index < _posts.length) {
                    return _buildPostItem(_posts[index]);
                  }
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
              ),
            ),
    );
  }
}