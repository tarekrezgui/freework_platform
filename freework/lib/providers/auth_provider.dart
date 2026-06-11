import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  Utilisateur? _user;
  bool _isLoading = false;
  String? _error;

  Utilisateur? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isClient => _user?.isClient ?? false;
  bool get isFreelancer => _user?.isFreelancer ?? false;
  bool get isAdmin => _user?.isAdmin ?? false;

  Future<bool> tryAutoLogin() async {
    await ApiService.loadToken();
    if (!ApiService.isLoggedIn) return false;
    try {
      _user = await AuthService.me();
      notifyListeners();
      return true;
    } catch (_) {
      await ApiService.clearToken();
      return false;
    }
  }

  Future<bool> login(String email, String mdp) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final r = await AuthService.login(email, mdp);
      _user = Utilisateur.fromJson(r['user']);
      _isLoading = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString(); _isLoading = false; notifyListeners(); return false;
    }
  }

  Future<bool> register({
    required String nom, String? prenom, required String email,
    required String motDePasse, required String role,
  }) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final r = await AuthService.register(
        nom: nom, prenom: prenom, email: email,
        motDePasse: motDePasse, role: role);
      _user = Utilisateur.fromJson(r['user']);
      _isLoading = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString(); _isLoading = false; notifyListeners(); return false;
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    try { _user = await AuthService.me(); notifyListeners(); } catch (_) {}
  }
}