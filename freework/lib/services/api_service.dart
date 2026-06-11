import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static String? _token;

  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  static Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static String? get token => _token;
  static bool get isLoggedIn => _token != null;

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  static Future<dynamic> get(String endpoint) async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'), headers: _headers);
    return _handle(r);
  }

  static Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) async {
    final r = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: _headers,
      body: body != null ? jsonEncode(body) : null);
    return _handle(r);
  }

  static Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) async {
    final r = await http.put(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: _headers,
      body: body != null ? jsonEncode(body) : null);
    return _handle(r);
  }

  static Future<dynamic> delete(String endpoint) async {
    final r = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'), headers: _headers);
    return _handle(r);
  }

  static Future<dynamic> uploadFile(String endpoint, File file, String fieldName) async {
    final request = http.MultipartRequest(
      'POST', Uri.parse('${ApiConfig.baseUrl}$endpoint'));
    request.headers.addAll({
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    });
    request.files.add(await http.MultipartFile.fromPath(fieldName, file.path));
    final sr = await request.send();
    final r = await http.Response.fromStream(sr);
    return _handle(r);
  }

  static dynamic _handle(http.Response r) {
    final data = jsonDecode(r.body);
    if (r.statusCode >= 200 && r.statusCode < 300) return data;
    if (r.statusCode == 401) throw ApiException('Non authentifié.', 401);
    if (r.statusCode == 403) throw ApiException('Accès refusé.', 403);
    if (r.statusCode == 422) {
      throw ApiException(
        (data['errors'] ?? data['message'] ?? 'Erreur de validation').toString(), 422);
    }
    throw ApiException(data['message'] ?? 'Erreur serveur', r.statusCode);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
