import '../models/demande.dart';
import 'api_service.dart';

class PropositionService {
  static Future<Proposition> postuler(int demandeId) async {
    final r = await ApiService.post('/propositions', body: {'demande_id': demandeId});
    return Proposition.fromJson(r['proposition']);
  }

  static Future<void> accept(int freelancerId, int demandeId) async {
    await ApiService.post('/propositions/accept', body: {
      'freelancer_id': freelancerId, 'demande_id': demandeId,
    });
  }

  static Future<List<Proposition>> myPropositions() async {
    final r = await ApiService.get('/propositions/my');
    return (r as List).map((p) => Proposition.fromJson(p)).toList();
  }
}