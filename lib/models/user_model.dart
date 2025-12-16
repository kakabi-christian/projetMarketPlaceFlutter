class User {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String? role;
  final bool? isVerified;
  final String? password; // juste pour l'envoi, pas pour stockage

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    this.role,
    this.isVerified,
    this.password,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user_id'],
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      telephone: json['telephone'],
      role: json['role'],
      isVerified: json['is_verified'] ?? false,
      password: json['password'], // facultatif
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'role': role,
      'is_verified': isVerified,
      'password': password, // facultatif, juste pour envoyer
    };
  }
}
