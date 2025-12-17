// lib/models/post_model.dart

// --- Post Model ---
import 'artisan_model.dart';
class Post {
  final int id;
  final String titre;
  final String description;
  final String? mediaUrl;
  final String mediaType;
  final double? mediaSize;
  
  // Compteurs
  final int likesCount;
  final int commentsCount;
  
  // ➡️ AJOUT 1 : Statut de like pour l'utilisateur actuel
  final bool isLiked; 
  
  final DateTime createdAt;
  final Artisan? artisan;

  Post({
    required this.id,
    required this.titre,
    required this.description,
    this.mediaUrl,
    required this.mediaType,
    this.mediaSize,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked, // ⬅️ NOUVEAU
    required this.createdAt,
    this.artisan,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      titre: json['titre'],
      description: json['description'] ?? '',
      mediaUrl: json['media_url'],
      mediaType: json['media_type'],
      mediaSize: json['media_size']?.toDouble(),
      likesCount: json['likes_count'] ?? 0,
      commentsCount: json['comments_count'] ?? 0,
      isLiked: json['is_liked'] ?? false, // ⬅️ NOUVEAU: Par défaut à false si l'API ne le fournit pas
      createdAt: DateTime.parse(json['created_at']),
      artisan: json['artisan'] != null ? Artisan.fromJson(json['artisan']) : null,
    );
  }

  // ➡️ AJOUT 2 : Méthode copyWith
  // Elle permet de créer une nouvelle instance du Post en changeant uniquement les champs spécifiés (comme likesCount ou isLiked)
  Post copyWith({
    int? id,
    String? titre,
    String? description,
    String? mediaUrl,
    String? mediaType,
    double? mediaSize,
    int? likesCount,
    int? commentsCount,
    bool? isLiked, // ⬅️ NOUVEAU PARAMÈTRE
    DateTime? createdAt,
    Artisan? artisan,
  }) {
    return Post(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      mediaSize: mediaSize ?? this.mediaSize,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked, // ⬅️ MISE À JOUR
      createdAt: createdAt ?? this.createdAt,
      artisan: artisan ?? this.artisan,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'media_size': mediaSize,
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'is_liked': isLiked, // Optionnel, si vous sérialisez le modèle vers JSON
      'created_at': createdAt.toIso8601String(),
      'artisan': artisan?.toJson(),
    };
  }
}
