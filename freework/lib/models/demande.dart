import 'utilisateur.dart';

class Demande {
  final int id;
  final int clientId;
  final String description;
  final String? datePublication;
  final String? deadline;
  final double? budget;
  final String? dateExpiration;
  final String statut;
  final ClientModel? client;
  final List<Proposition>? propositions;

  Demande({required this.id, required this.clientId, required this.description,
    this.datePublication, this.deadline, this.budget, this.dateExpiration,
    this.statut = 'ouverte', this.client, this.propositions});

  factory Demande.fromJson(Map<String, dynamic> j) => Demande(
    id: j['id'], clientId: j['client_id'], description: j['description'] ?? '',
    datePublication: j['date_publication'], deadline: j['deadline'],
    budget: j['budget'] != null ? (j['budget']).toDouble() : null,
    dateExpiration: j['date_expiration'], statut: j['statut'] ?? 'ouverte',
    client: j['client'] != null ? ClientModel.fromJson(j['client']) : null,
    propositions: j['propositions'] != null
        ? (j['propositions'] as List).map((p) => Proposition.fromJson(p)).toList()
        : null,
  );
}

class Proposition {
  final int? id;
  final int freelancerId;
  final int demandeId;
  final String? dateProposition;
  final bool accepted;
  final FreelancerModel? freelancer;
  final Demande? demande;

  Proposition({this.id, required this.freelancerId, required this.demandeId,
    this.dateProposition, this.accepted = false, this.freelancer, this.demande});

  factory Proposition.fromJson(Map<String, dynamic> j) => Proposition(
    id: j['id'], freelancerId: j['freelancer_id'], demandeId: j['demande_id'],
    dateProposition: j['date_proposition'],
    accepted: j['accepted'] == true || j['accepted'] == 1,
    freelancer: j['freelancer'] != null ? FreelancerModel.fromJson(j['freelancer']) : null,
    demande: j['demande'] != null ? Demande.fromJson(j['demande']) : null,
  );

  String get statutText => accepted ? 'Acceptée' : 'En attente';
}