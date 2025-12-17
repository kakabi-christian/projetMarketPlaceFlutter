class PostComment {
  final int id;
  final int postId;
  final int userId;
  final String userName; // Nom complet de l'utilisateur qui a commenté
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
    // Le nom de l'utilisateur est formaté par Django : f"{user.nom} {user.prenom}"
    final String? createdAtString = json['created_at'];
    final String? updatedAtString = json['updated_at'];
    
    return PostComment(
      id: json['id'],
      postId: json['post_id'] ?? json['post'], // Gère les variations dans l'API
      userId: json['user_id'],
      userName: json['user_name'] ?? 'Utilisateur inconnu',
      commentaire: json['commentaire'],
      createdAt: createdAtString != null ? DateTime.parse(createdAtString) : DateTime.now(),
      updatedAt: updatedAtString != null ? DateTime.parse(updatedAtString) : null,
      isDeleted: json['is_deleted'] ?? false,
    );
  }
  
  // Fonction utilitaire pour le tri
  static List<PostComment> listFromJson(List<dynamic> jsonList) {
    return jsonList.map((json) => PostComment.fromJson(json)).toList();
  }
}