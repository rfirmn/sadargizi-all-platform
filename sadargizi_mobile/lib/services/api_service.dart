import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Terpusat HTTP client untuk semua komunikasi dengan backend NutriScan.
/// Semua request melewati class ini untuk memastikan:
/// - JWT token otomatis disertakan di header Authorization
/// - Error parsing yang konsisten
/// - Base URL terpusat (mudah diganti untuk dev/staging/prod)
class ApiService {
  // =============================================
  // KONFIGURASI URL
  // =============================================

  /// Base URL backend. Ganti sesuai environment:
  /// - Android emulator  → 'http://10.0.2.2:5001/api'
  /// - iOS simulator     → 'http://localhost:5001/api'
  /// - Physical device   → 'http://<IP_LAPTOP>:5001/api'
  static const String baseUrl = "http://127.0.0.1:5001/api"; // 'http://10.0.2.2:5001/api';

  static const String _tokenKey = 'auth_token';

  // =============================================
  // TOKEN MANAGEMENT
  // =============================================

  /// Simpan JWT token ke SharedPreferences
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Ambil JWT token dari SharedPreferences (null jika belum login)
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Hapus JWT token (untuk logout)
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // =============================================
  // HEADER HELPERS
  // =============================================

  /// Header dengan Content-Type JSON (tanpa auth — untuk login/register)
  static Map<String, String> get _jsonHeaders => {
        'Content-Type': 'application/json',
      };

  /// Header dengan Content-Type JSON + Authorization Bearer token
  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // =============================================
  // HTTP METHODS
  // =============================================

  /// HTTP GET dengan auth token
  static Future<http.Response> get(String endpoint) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$baseUrl$endpoint');
    final response = await http.get(uri, headers: headers);
    _logRequest('GET', uri, response.statusCode);
    return response;
  }

  /// HTTP POST dengan JSON body (tanpa auth — untuk login/register)
  static Future<http.Response> postPublic(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final response = await http.post(
      uri,
      headers: _jsonHeaders,
      body: jsonEncode(body),
    );
    _logRequest('POST', uri, response.statusCode);
    return response;
  }

  /// HTTP POST dengan JSON body + auth token
  static Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$baseUrl$endpoint');
    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode(body),
    );
    _logRequest('POST', uri, response.statusCode);
    return response;
  }

  /// HTTP PUT dengan JSON body + auth token
  static Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$baseUrl$endpoint');
    final response = await http.put(
      uri,
      headers: headers,
      body: jsonEncode(body),
    );
    _logRequest('PUT', uri, response.statusCode);
    return response;
  }

  /// HTTP DELETE + auth token
  static Future<http.Response> delete(String endpoint) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$baseUrl$endpoint');
    final response = await http.delete(uri, headers: headers);
    _logRequest('DELETE', uri, response.statusCode);
    return response;
  }

  /// HTTP POST multipart (untuk upload gambar ke /scan)
  /// Mengirim file gambar dengan field name 'image'
  static Future<http.StreamedResponse> multipartPost(
    String endpoint,
    File imageFile,
  ) async {
    final token = await getToken();
    final uri = Uri.parse('$baseUrl$endpoint');

    final request = http.MultipartRequest('POST', uri);

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path),
    );

    _logRequest('POST (multipart)', uri, null);
    return request.send();
  }

  // =============================================
  // RESPONSE PARSER
  // =============================================

  /// Parse response body menjadi Map. Throw exception jika status di luar 2xx.
  static Map<String, dynamic> parseResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    // Ambil pesan error dari backend
    final errorMessage = body['error'] as String? ?? 'Terjadi kesalahan.';
    throw ApiException(errorMessage, response.statusCode);
  }

  // =============================================
  // LOGGING
  // =============================================

  static void _logRequest(String method, Uri uri, int? statusCode) {
    final status = statusCode != null ? ' → $statusCode' : '';
    // ignore: avoid_print
    print('🌐 [$method] $uri$status');
  }
}

/// Exception khusus untuk error API dengan status code
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isServerError => statusCode >= 500;
}
