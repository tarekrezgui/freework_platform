import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../services/freelancer_service.dart';

class FreelancerProvider extends ChangeNotifier {
  List<FreelancerModel> _freelancers = [];
  bool _isLoading = false;

  List<FreelancerModel> get freelancers => _freelancers;
  bool get isLoading => _isLoading;

  Future<void> loadFreelancers({int page = 1}) async {
    _isLoading = true; notifyListeners();
    try {
      _freelancers = await FreelancerService.getAll(page: page);
    } catch (_) {}
    _isLoading = false; notifyListeners();
  }
}