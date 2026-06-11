import '../models/utilisateur.dart';
import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String mdp) async {
    final r = await ApiService.post('/login', body: {
      'email': email, 'mot_de_passe': mdp,
    });
    if (r['token'] != null) await ApiService.saveToken(r['token']);
    return Map<String, dynamic>.from(r);
  }

  static Future<Map<String, dynamic>> register({
    required String nom, String? prenom, required String email,
    required String motDePasse, required String role,
  }) async {
    final r = await ApiService.post('/register', body: {
      'nom': nom, 'prenom': prenom, 'email': email,
      'mot_de_passe': motDePasse, 'role': role,
    });
    if (r['token'] != null) await ApiService.saveToken(r['token']);
    return Map<String, dynamic>.from(r);
  }

  static Future<Utilisateur> me() async {
    final r = await ApiService.get('/me');
    return Utilisateur.fromJson(r['user']);
  }

  static Future<void> logout() async {
    try { await ApiService.post('/logout'); } catch (_) {}
    await ApiService.clearToken();
  }
}