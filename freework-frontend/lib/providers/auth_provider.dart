import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _user;
  bool _isLoading = false;
  String? _error;
  
  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  String? get userRole => _user?['role'];
  
  // Add this getter
  bool get isClient => userRole == 'client';
  
  // Add this getter for freelancer check
  bool get isFreelancer => userRole == 'freelancer';
  
  // Add this getter for admin check
  bool get isAdmin => userRole == 'admin';
  
  // Register
  Future<bool> register({
    required String nom,
    required String email,
    required String motDePasse,
    required String role,
    String? prenom,
    String? numTel,
    String? adresse,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    final result = await ApiService.register(
      nom: nom,
      email: email,
      motDePasse: motDePasse,
      role: role,
      prenom: prenom,
      numTel: numTel,
      adresse: adresse,
    );
    
    if (result['success']) {
      _user = result['user'];
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Login
  Future<bool> login(String email, String motDePasse) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    final result = await ApiService.login(email, motDePasse);
    
    if (result['success']) {
      _user = result['user'];
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    await ApiService.logout();
    _user = null;
    _isLoading = false;
    notifyListeners();
  }
  
  // Load user (called on app start)
  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();
    
    final result = await ApiService.getMe();
    
    if (result['success']) {
      _user = result['user'];
    } else {
      _user = null;
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}