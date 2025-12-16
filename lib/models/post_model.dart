// lib/models/post_model.dart
class Post {
  final int id;
  final String titre;
  final String description;
  final String? mediaUrl;
  final String mediaType;
  final double? mediaSize;
  final int likesCount;
  final int commentsCount;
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
      createdAt: DateTime.parse(json['created_at']),
      artisan: json['artisan'] != null ? Artisan.fromJson(json['artisan']) : null,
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
      'created_at': createdAt.toIso8601String(),
      'artisan': artisan?.toJson(),
    };
  }
}

class Artisan {
  final int id;
  final String nom;
  final String prenom;
  final bool isVerified;

  Artisan({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.isVerified,
  });

  factory Artisan.fromJson(Map<String, dynamic> json) {
    return Artisan(
      id: json['id'],
      nom: json['nom'],
      prenom: json['prenom'],
      isVerified: json['is_verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'is_verified': isVerified,
    };
  }
}