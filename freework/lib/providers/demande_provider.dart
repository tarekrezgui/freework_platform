import 'package:flutter/material.dart';
import '../models/demande.dart';
import '../services/demande_service.dart';

class DemandeProvider extends ChangeNotifier {
  List<Demande> _demandes = [];
  bool _isLoading = false;
  String? _error;

  List<Demande> get demandes => _demandes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDemandes({int page = 1}) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      _demandes = await DemandeService.getAll(page: page);
    } catch (e) { _error = e.toString(); }
    _isLoading = false; notifyListeners();
  }

  Future<bool> createDemande({
    required String description, double? budget,
    String? deadline, String? dateExpiration,
  }) async {
    _isLoading = true; notifyListeners();
    try {
      final d = await DemandeService.create(
        description: description, budget: budget,
        deadline: deadline, dateExpiration: dateExpiration);
      _demandes.insert(0, d);
      _isLoading = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString(); _isLoading = false; notifyListeners(); return false;
    }
  }

  Future<bool> deleteDemande(int id) async {
    try {
      await DemandeService.delete(id);
      _demandes.removeWhere((d) => d.id == id);
      notifyListeners(); return true;
    } catch (e) { _error = e.toString(); notifyListeners(); return false; }
  }
}