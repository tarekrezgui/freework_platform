class Specialite {
  final int id;
  final String nom;

  Specialite({
    required this.id,
    required this.nom,
  });

  factory Specialite.fromJson(Map<String, dynamic> json) {
    return Specialite(
      id: json['id'],
      nom: json['nom'] ?? json['nom_specialite'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
    };
  }
}