class Utilisateur {
  final int id;
  final String nom;
  final String? prenom;
  final String email;
  final String role;
  final String? numTel;
  final String? adresse;
  final String? dateInscription;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    this.prenom,
    this.numTel,
    this.adresse,
    this.dateInscription,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'],
      nom: json['nom'] ?? '',
      prenom: json['prenom'],
      email: json['email'] ?? '',
      role: json['role'] ?? 'client',
      numTel: json['num_tel'],
      adresse: json['adresse'],
      dateInscription: json['date_inscription'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'role': role,
      'num_tel': numTel,
      'adresse': adresse,
      'date_inscription': dateInscription,
    };
  }

  String get fullName {
    if (prenom != null && prenom!.isNotEmpty) {
      return '$prenom $nom';
    }
    return nom;
  }
}