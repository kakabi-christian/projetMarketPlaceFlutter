class PostComment {
  final int id;
  final int postId;
  final int userId;
  final String userName;
  final String commentaire;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;

  PostComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.commentaire,
    required this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
  });

  factory PostComment.fromJson(Map<String, dynamic> json) {
    try {
      // Extraction sécurisée des dates
      final String? createdAtString = json['created_at'];
      final String? updatedAtString = json['updated_at'];
      
      // Gestion du post_id avec fallback
      int? postId = json['post_id'];
      if (postId == null) {
        // Si post_id est null, essayer de récupérer depuis 'post'
        final dynamic postValue = json['post'];
        if (postValue is int) {
          postId = postValue;
        } else if (postValue is Map) {
          postId = postValue['id'];
        }
      }
      
      // Si toujours null, erreur critique
      if (postId == null) {
        throw Exception('post_id est requis mais null dans la réponse: ${json.toString()}');
      }
      
      // Gestion du user_id
      final int? userId = json['user_id'];
      if (userId == null) {
        throw Exception('user_id est requis mais null dans la réponse');
      }
      
      return PostComment(
        id: json['id'] ?? 0,
        postId: postId,
        userId: userId,
        userName: json['user_name']?.toString().trim() ?? 'Utilisateur inconnu',
        commentaire: json['commentaire']?.toString() ?? '',
        createdAt: createdAtString != null 
            ? DateTime.parse(createdAtString) 
            : DateTime.now(),
        updatedAt: updatedAtString != null 
            ? DateTime.parse(updatedAtString) 
            : null,
        isDeleted: json['is_deleted'] ?? false,
      );
    } catch (e) {
      print('❌ Erreur parsing PostComment: $e');
      print('📦 JSON reçu: $json');
      rethrow;
    }
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'post_id': postId,
      'user_id': userId,
      'user_name': userName,
      'commentaire': commentaire,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
  
  // Fonction utilitaire pour le tri
  static List<PostComment> listFromJson(List<dynamic> jsonList) {
    final List<PostComment> comments = [];
    for (var json in jsonList) {
      try {
        comments.add(PostComment.fromJson(json));
      } catch (e) {
        print('⚠️ Commentaire ignoré à cause d\'une erreur: $e');
      }
    }
    return comments;
  }
}