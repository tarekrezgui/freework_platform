import 'dart:io';
import '../models/utilisateur.dart';
import 'api_service.dart';

class FreelancerService {
  static Future<List<FreelancerModel>> getAll({int page = 1}) async {
    final r = await ApiService.get('/freelancers?page=$page');
    return (r['data'] as List).map((f) => FreelancerModel.fromJson(f)).toList();
  }

  static Future<FreelancerModel> getById(int id) async {
    return FreelancerModel.fromJson(await ApiService.get('/freelancers/$id'));
  }

  static Future<void> uploadPhoto(File photo) async {
    await ApiService.uploadFile('/freelancers/photo', photo, 'photo');
  }

  static Future<void> updateProfile({
    String? nom, String? prenom, String? numTel,
    String? adresse, String? portfolio, String? bio,
  }) async {
    final body = <String, dynamic>{};
    if (nom != null) body['nom'] = nom;
    if (prenom != null) body['prenom'] = prenom;
    if (numTel != null) body['num_tel'] = numTel;
    if (adresse != null) body['adresse'] = adresse;
    if (portfolio != null) body['portfolio'] = portfolio;
    if (bio != null) body['bio'] = bio;
    await ApiService.put('/freelancers/profile', body: body);
  }

  static Future<void> addSpecialites(List<int> ids) async {
    await ApiService.post('/freelancers/specialites', body: {'specialite_ids': ids});
  }
}