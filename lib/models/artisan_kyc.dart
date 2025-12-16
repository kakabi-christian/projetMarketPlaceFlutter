// Fichier : lib/models/artisan_kyc.dart

/// Représente les données d'un dossier KYC (Know Your Customer) d'un artisan.
class ArtisanKYC {
  // Propriétés du modèle correspondant au backend
  final int? id; // L'ID unique du KYC (généré par la DB)
  final int artisanId; // L'ID de l'Artisan associé (clé étrangère)

  // Ces champs contiendront l'URL complète pour accéder à l'image stockée sur le serveur
  final String photoProfilUrl;
  final String cniUrl;

  final String statut; // PENDING, APPROVED, REJECTED

  // Champs de date (optionnels pour la lecture)
  final DateTime? verifiedAt;
  final DateTime? createdAt;

  ArtisanKYC({
    this.id,
    required this.artisanId,
    required this.photoProfilUrl,
    required this.cniUrl,
    this.statut = 'PENDING',
    this.verifiedAt,
    this.createdAt,
  });

  // Factory constructor pour créer un objet ArtisanKYC à partir d'un Map (JSON)
  factory ArtisanKYC.fromJson(Map<String, dynamic> json) {
    // Helper function pour convertir les chaînes de date/heure en DateTime
    DateTime? _parseDate(dynamic dateStr) {
      if (dateStr == null) return null;
      if (dateStr is String) return DateTime.tryParse(dateStr);
      return null;
    }

    return ArtisanKYC(
      id: json['id'],
      // En Dart, les clés des clés étrangères sont souvent nommées en camelCase
      artisanId: json['artisan_id'],
      // Le backend renvoie le chemin relatif (ex: 'media/kyc/photos/image.jpg')
      photoProfilUrl: json['photo_profil'],
      cniUrl: json['cni'],
      statut: json['statut'] ?? 'PENDING',
      verifiedAt: _parseDate(json['verified_at']),
      createdAt: _parseDate(json['created_at']),
    );
  }

  // Méthode pour convertir l'objet ArtisanKYC en Map (rarement utilisé pour le KYC lui-même,
  // car l'upload est en multipart, mais utile pour d'autres opérations).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'artisan_id': artisanId,
      'photo_profil': photoProfilUrl,
      'cni': cniUrl,
      'statut': statut,
      'verified_at': verifiedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
