import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;

class ApiService {
  // For Android emulator
  static const String baseUrl = 'http://localhost:8000/api';
  // For physical device, change to your PC's IP
  // static const String baseUrl = 'http://192.168.1.x:8000/api';
  
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
  
  static Future<Map<String, String>> _getHeaders({bool withAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (withAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    
    return headers;
  }
  
  // Register
  static Future<Map<String, dynamic>> register({
    required String nom,
    required String email,
    required String motDePasse,
    required String role,
    String? prenom,
    String? numTel,
    String? adresse,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: await _getHeaders(withAuth: false),
        body: jsonEncode({
          'nom': nom,
          'email': email,
          'mot_de_passe': motDePasse,
          'role': role,
          'prenom': prenom,
          'num_tel': numTel,
          'adresse': adresse,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        await saveToken(data['token']);
        return {'success': true, 'user': data['user'], 'token': data['token']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Registration failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Login
  static Future<Map<String, dynamic>> login(String email, String motDePasse) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: await _getHeaders(withAuth: false),
        body: jsonEncode({
          'email': email,
          'mot_de_passe': motDePasse,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        await saveToken(data['token']);
        return {'success': true, 'user': data['user'], 'token': data['token']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Logout
  static Future<Map<String, dynamic>> logout() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: await _getHeaders(withAuth: true),
      );
      
      final data = jsonDecode(response.body);
      await deleteToken();
      return {'success': true, 'message': data['message'] ?? 'Logged out'};
    } catch (e) {
      await deleteToken();
      return {'success': true, 'message': 'Logged out'};
    }
  }
  
  // Get current user (me)
  static Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/me'),
        headers: await _getHeaders(withAuth: true),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'user': data['user']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to get user'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Get all demandes (projects)
  static Future<Map<String, dynamic>> getDemandes({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/demandes?page=$page'),
        headers: await _getHeaders(withAuth: false),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': 'Failed to load demandes'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Get demande by ID
  static Future<Map<String, dynamic>> getDemande(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/demandes/$id'),
        headers: await _getHeaders(withAuth: false),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'demande': data};
      } else {
        return {'success': false, 'message': 'Failed to load demande'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Create demande (client only)
  static Future<Map<String, dynamic>> createDemande({
    required String description,
    double? budget,
    String? deadline,
    String? dateExpiration,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/demandes'),
        headers: await _getHeaders(withAuth: true),
        body: jsonEncode({
          'description': description,
          'budget': budget,
          'deadline': deadline,
          'date_expiration': dateExpiration,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return {'success': true, 'demande': data['demande']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to create demande'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Create proposition (apply to job)
  static Future<Map<String, dynamic>> createProposition(int demandeId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/propositions'),
        headers: await _getHeaders(withAuth: true),
        body: jsonEncode({
          'demande_id': demandeId,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return {'success': true, 'proposition': data['proposition']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to apply'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Accept proposition (client only)
  static Future<Map<String, dynamic>> acceptProposition(int propositionId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/propositions/$propositionId/accept'),
        headers: await _getHeaders(withAuth: true),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'proposition': data['proposition']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to accept proposition'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Get freelancers
  static Future<Map<String, dynamic>> getFreelancers({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/freelancers?page=$page'),
        headers: await _getHeaders(withAuth: false),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': 'Failed to load freelancers'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Get freelancer by ID
  static Future<Map<String, dynamic>> getFreelancer(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/freelancers/$id'),
        headers: await _getHeaders(withAuth: false),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'freelancer': data};
      } else {
        return {'success': false, 'message': 'Failed to load freelancer'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Get my propositions (freelancer only)
  static Future<Map<String, dynamic>> getMyPropositions() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/propositions/my'),
        headers: await _getHeaders(withAuth: true),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'propositions': data};
      } else {
        return {'success': false, 'message': 'Failed to load propositions'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Create evaluation (client only)
  static Future<Map<String, dynamic>> createEvaluation({
    required int freelancerId,
    required int note,
    String? commentaire,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/evaluations'),
        headers: await _getHeaders(withAuth: true),
        body: jsonEncode({
          'freelancer_id': freelancerId,
          'note': note,
          'commentaire': commentaire,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return {'success': true, 'evaluation': data['evaluation']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to submit evaluation'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Get freelancer evaluations
  static Future<Map<String, dynamic>> getFreelancerEvaluations(int freelancerId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/evaluations/freelancer/$freelancerId'),
        headers: await _getHeaders(withAuth: false),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'evaluations': data};
      } else {
        return {'success': false, 'message': 'Failed to load evaluations'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Update profile (freelancer)
  static Future<Map<String, dynamic>> updateProfile({
    String? bio,
    String? portfolio,
    String? nom,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/freelancers/profile'),
        headers: await _getHeaders(withAuth: true),
        body: jsonEncode({
          if (bio != null) 'bio': bio,
          if (portfolio != null) 'portfolio': portfolio,
          if (nom != null) 'nom': nom,
        }),
      );
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'success': true, 'freelancer': data['freelancer']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to update profile'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
  
  // Upload photo
  static Future<Map<String, dynamic>> uploadPhoto(File photoFile) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/freelancers/photo'),
      );
      
      final token = await getToken();
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          photoFile.path,
          contentType: MediaType('image', path.extension(photoFile.path).substring(1)),
        ),
      );
      
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final data = jsonDecode(responseData);
      
      if (response.statusCode == 200) {
        return {'success': true, 'photo_url': data['photo_url']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to upload photo'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
}