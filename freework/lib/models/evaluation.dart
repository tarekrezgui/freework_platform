import 'utilisateur.dart';

class Evaluation {
  final int id;
  final int clientId;
  final int freelancerId;
  final int note;
  final String? commentaire;
  final String? dateEvaluation;
  final ClientModel? client;

  Evaluation({required this.id, required this.clientId, required this.freelancerId,
    required this.note, this.commentaire, this.dateEvaluation, this.client});

  factory Evaluation.fromJson(Map<String, dynamic> j) => Evaluation(
    id: j['id'], clientId: j['client_id'],
    freelancerId: j['freelancer_id'], note: j['note'] ?? 0,
    commentaire: j['commentaire'], dateEvaluation: j['date_evaluation'],
    client: j['client'] != null ? ClientModel.fromJson(j['client']) : null,
  );
}