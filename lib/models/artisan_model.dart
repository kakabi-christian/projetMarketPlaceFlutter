// lib/models/artisan_model.dart

class Artisan {
  final int id;
  final int userId; // L'ID de la table User (crucial pour la messagerie)
  final String nom;
  final String prenom;
  final double? rating;
  final String? description;
  final String? adresse;
  final double? latitude;
  final double? longitude;
  final bool? isVerified;

  Artisan({
    required this.id,
    required this.userId,
    this.nom = '',
    this.prenom = '',
    this.rating,
    this.description,
    this.adresse,
    this.latitude,
    this.longitude,
    this.isVerified,
  });

  factory Artisan.fromJson(Map<String, dynamic> json) {
    // 1. Extraction intelligente de l'ID Utilisateur (User)
    int extractedUserId = 0;
    
    if (json['user'] != null) {
      if (json['user'] is int) {
        // Cas : Django renvoie "user": 12
        extractedUserId = json['user'];
      } else if (json['user'] is Map) {
        // Cas : Django renvoie "user": {"id": 12, "nom": "..."}
        extractedUserId = json['user']['id'] ?? json['user']['user_id'] ?? 0;
      }
    } else if (json['user_id'] != null) {
      // Cas : La clé s'appelle explicitement user_id
      extractedUserId = int.tryParse(json['user_id'].toString()) ?? 0;
    }

    return Artisan(
      id: json['id'] ?? 0,
      userId: extractedUserId,
      // On récupère les noms soit à la racine de l'artisan, soit dans l'objet user imbriqué
      nom: json['nom'] ?? (json['user'] is Map ? json['user']['nom'] : '') ?? '',
      prenom: json['prenom'] ?? (json['user'] is Map ? json['user']['prenom'] : '') ?? '',
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) : null,
      description: json['description'] ?? '',
      adresse: json['adresse'] ?? '',
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      isVerified: json['is_verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'description': description,
      'adresse': adresse,
      'latitude': latitude,
      'longitude': longitude,
      'is_verified': isVerified,
    };
  }
}