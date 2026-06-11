import '../models/evaluation.dart';
import 'api_service.dart';

class EvaluationService {
  static Future<Evaluation> create({
    required int freelancerId, required int note, String? commentaire,
  }) async {
    final r = await ApiService.post('/evaluations', body: {
      'freelancer_id': freelancerId, 'note': note,
      if (commentaire != null) 'commentaire': commentaire,
    });
    return Evaluation.fromJson(r['evaluation']);
  }

  static Future<List<Evaluation>> getForFreelancer(int id) async {
    final r = await ApiService.get('/evaluations/user/$id');
    return (r as List).map((e) => Evaluation.fromJson(e)).toList();
  }
}