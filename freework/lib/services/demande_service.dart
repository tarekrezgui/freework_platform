import '../models/demande.dart';
import 'api_service.dart';

class DemandeService {
  static Future<List<Demande>> getAll({int page = 1}) async {
    final r = await ApiService.get('/demandes?page=$page');
    return (r['data'] as List).map((d) => Demande.fromJson(d)).toList();
  }

  static Future<Demande> getById(int id) async {
    final r = await ApiService.get('/demandes/$id');
    return Demande.fromJson(r);
  }

  static Future<Demande> create({
    required String description, double? budget,
    String? deadline, String? dateExpiration,
  }) async {
    final body = <String, dynamic>{'description': description};
    if (budget != null) body['budget'] = budget;
    if (deadline != null) body['deadline'] = deadline;
    if (dateExpiration != null) body['date_expiration'] = dateExpiration;
    final r = await ApiService.post('/demandes', body: body);
    return Demande.fromJson(r['demande']);
  }

  static Future<void> delete(int id) async {
    await ApiService.delete('/demandes/$id');
  }
}