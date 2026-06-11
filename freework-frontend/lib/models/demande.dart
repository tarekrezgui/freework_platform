class Demande {
  final int id;
  final String description;
  final String statut;
  final double? budget;
  final String? deadline;
  final String? dateExpiration;
  final String datePublication;
  final Map<String, dynamic>? client;

  Demande({
    required this.id,
    required this.description,
    required this.statut,
    required this.datePublication,
    this.budget,
    this.deadline,
    this.dateExpiration,
    this.client,
  });

  factory Demande.fromJson(Map<String, dynamic> json) {
    return Demande(
      id: json['id'],
      description: json['description'] ?? '',
      statut: json['statut'] ?? 'ouverte',
      datePublication: json['date_publication'] ?? DateTime.now().toIso8601String(),
      budget: json['budget'] != null ? double.parse(json['budget'].toString()) : null,
      deadline: json['deadline'],
      dateExpiration: json['date_expiration'],
      client: json['client'],
    );
  }

  String get clientNom {
    if (client != null) {
      final utilisateur = client!['utilisateur'];
      if (utilisateur != null) {
        final nom = utilisateur['nom'] ?? '';
        final prenom = utilisateur['prenom'];
        if (prenom != null && prenom.isNotEmpty) {
          return '$prenom $nom';
        }
        return nom;
      }
    }
    return 'Client inconnu';
  }

  String get formattedBudget {
    if (budget == null) return 'Non spécifié';
    return '${budget!.toInt()} DA';
  }

  bool get isOpen => statut == 'ouverte';
  bool get isInProgress => statut == 'en_cours';
  bool get isClosed => statut == 'fermee';
}