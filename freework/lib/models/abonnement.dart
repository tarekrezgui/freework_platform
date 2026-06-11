class Abonnement {
  final int id;
  final int utilisateurId;
  final String? userType;
  final String type;
  final String dateDebut;
  final String dateFin;
  final double prix;
  final bool actif;

  Abonnement({required this.id, required this.utilisateurId, this.userType,
    required this.type, required this.dateDebut, required this.dateFin,
    required this.prix, this.actif = true});

  factory Abonnement.fromJson(Map<String, dynamic> j) => Abonnement(
    id: j['id'], utilisateurId: j['utilisateur_id'],
    userType: j['user_type'], type: j['type'] ?? '',
    dateDebut: j['date_debut'] ?? '', dateFin: j['date_fin'] ?? '',
    prix: (j['prix'] ?? 0).toDouble(),
    actif: j['actif'] == true || j['actif'] == 1,
  );
}