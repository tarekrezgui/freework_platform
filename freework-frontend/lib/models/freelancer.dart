import 'utilisateur.dart';
import 'specialite.dart';
import 'evaluation.dart';

class Freelancer {
  final int id;
  final double noteMoyenne;
  final String? portfolio;
  final String? bio;
  final String? photoProfil;
  final String? photoUrl;
  final Utilisateur utilisateur;
  final List<Specialite> specialites;
  final List<Evaluation>? evaluations;

  Freelancer({
    required this.id,
    required this.noteMoyenne,
    required this.utilisateur,
    this.portfolio,
    this.bio,
    this.photoProfil,
    this.photoUrl,
    this.specialites = const [],
    this.evaluations,
  });

  factory Freelancer.fromJson(Map<String, dynamic> json) {
    return Freelancer(
      id: json['id'],
      noteMoyenne: (json['note_moyenne'] ?? 0).toDouble(),
      portfolio: json['portfolio'],
      bio: json['bio'],
      photoProfil: json['photo_profil'],
      photoUrl: json['photo_url'],
      utilisateur: Utilisateur.fromJson(json['utilisateur']),
      specialites: json['specialites'] != null
          ? (json['specialites'] as List)
              .map((s) => Specialite.fromJson(s))
              .toList()
          : [],
      evaluations: json['evaluations'] != null
          ? (json['evaluations'] as List)
              .map((e) => Evaluation.fromJson(e))
              .toList()
          : null,
    );
  }

  String get fullName => utilisateur.fullName;
  String get displayName => utilisateur.nom;
  
  String get formattedRating {
    if (noteMoyenne == 0) return 'Nouveau';
    return noteMoyenne.toStringAsFixed(1);
  }
  
  bool get hasPhoto => photoUrl != null && photoUrl!.isNotEmpty;
}