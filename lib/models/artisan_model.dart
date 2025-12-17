// lib/models/artisan_model.dart
class Artisan {
  final int id;
  final int userId;
  final String nom; // prénom/nom du propriétaire (s'il est fourni par le backend)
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

  // Convertir JSON en objet Artisan
  factory Artisan.fromJson(Map<String, dynamic> json) {
    return Artisan(
      id: json['id'],
      userId: json['user_id'] ?? json['user'] ?? 0,
      nom: json['nom'] ?? json['nom_complete'] ?? '',
      prenom: json['prenom'] ?? '',
      rating: json['rating'] != null
          ? double.tryParse(json['rating'].toString())
          : null,
      description: json['description'],
      adresse: json['adresse'],
      latitude: (json['latitude'] != null)
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: (json['longitude'] != null)
          ? double.tryParse(json['longitude'].toString())
          : null,
      isVerified: json['is_verified'] ?? false,
    );
  }

  // Convertir objet Artisan en JSON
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
