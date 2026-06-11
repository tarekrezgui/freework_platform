import 'package:flutter/material.dart';
import '../models/demande.dart';
import '../services/proposition_service.dart';

class PropositionProvider extends ChangeNotifier {
  List<Proposition> _propositions = [];
  bool _isLoading = false;
  String? _error;

  List<Proposition> get propositions => _propositions;
  bool get isLoading => _isLoading;

  Future<void> loadMyPropositions() async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      _propositions = await PropositionService.myPropositions();
    } catch (e) { _error = e.toString(); }
    _isLoading = false; notifyListeners();
  }

  Future<bool> postuler(int demandeId) async {
    _isLoading = true; notifyListeners();
    try {
      final p = await PropositionService.postuler(demandeId);
      _propositions.insert(0, p);
      _isLoading = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString(); _isLoading = false; notifyListeners(); return false;
    }
  }

  Future<bool> acceptProposition(int freelancerId, int demandeId) async {
    try {
      await PropositionService.accept(freelancerId, demandeId);
      notifyListeners(); return true;
    } catch (e) { _error = e.toString(); notifyListeners(); return false; }
  }
}