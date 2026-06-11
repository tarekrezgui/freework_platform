class Utilisateur {
  final int id;
  final String nom;
  final String? prenom;
  final String email;
  final String role;
  final String? dateInscription;
  final ClientModel? client;
  final FreelancerModel? freelancer;

  Utilisateur({required this.id, required this.nom, this.prenom,
    required this.email, required this.role,
    this.dateInscription, this.client, this.freelancer});

  factory Utilisateur.fromJson(Map<String, dynamic> j) => Utilisateur(
    id: j['id'], nom: j['nom'] ?? '', prenom: j['prenom'],
    email: j['email'] ?? '', role: j['role'] ?? '',
    dateInscription: j['date_inscription'],
    client: j['client'] != null ? ClientModel.fromJson(j['client']) : null,
    freelancer: j['freelancer'] != null ? FreelancerModel.fromJson(j['freelancer']) : null,
  );

  String get fullName => '$nom ${prenom ?? ""}'.trim();
  bool get isClient => role == 'client';
  bool get isFreelancer => role == 'freelancer';
  bool get isAdmin => role == 'admin';
}

class ClientModel {
  final int id;
  final int utilisateurId;
  final Utilisateur? utilisateur;

  ClientModel({required this.id, required this.utilisateurId, this.utilisateur});

  factory ClientModel.fromJson(Map<String, dynamic> j) => ClientModel(
    id: j['id'], utilisateurId: j['utilisateur_id'],
    utilisateur: j['utilisateur'] != null ? Utilisateur.fromJson(j['utilisateur']) : null,
  );
}

class FreelancerModel {
  final int id;
  final int utilisateurId;
  final String? portfolio;
  final double noteMoyenne;
  final String? photoProfil;
  final String? bio;
  final Utilisateur? utilisateur;
  final List<Specialite>? specialites;

  FreelancerModel({required this.id, required this.utilisateurId,
    this.portfolio, this.noteMoyenne = 0, this.photoProfil,
    this.bio, this.utilisateur, this.specialites});

  factory FreelancerModel.fromJson(Map<String, dynamic> j) => FreelancerModel(
    id: j['id'], utilisateurId: j['utilisateur_id'],
    portfolio: j['portfolio'],
    noteMoyenne: (j['note_moyenne'] ?? 0).toDouble(),
    photoProfil: j['photo_profil'], bio: j['bio'],
    utilisateur: j['utilisateur'] != null ? Utilisateur.fromJson(j['utilisateur']) : null,
    specialites: j['specialites'] != null
        ? (j['specialites'] as List).map((s) => Specialite.fromJson(s)).toList()
        : null,
  );
}

class Specialite {
  final int id;
  final String nom;
  Specialite({required this.id, required this.nom});
  factory Specialite.fromJson(Map<String, dynamic> j) =>
      Specialite(id: j['id'], nom: j['nom'] ?? '');
}