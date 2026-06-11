import '../models/abonnement.dart';
import 'api_service.dart';

class AbonnementService {
  static Future<Abonnement?> getActive() async {
    final r = await ApiService.get('/abonnements');
    return r['abonnement'] != null ? Abonnement.fromJson(r['abonnement']) : null;
  }
}