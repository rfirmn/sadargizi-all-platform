import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

/// Provider untuk autentikasi user.
/// Menggantikan Firebase Auth — menggunakan REST API + JWT token.
class UserAuthProvider with ChangeNotifier {
  UserModel? _currentUser;
  bool _isCheckingAuth = true;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isCheckingAuth => _isCheckingAuth;
  String? get errorMessage => _errorMessage;

  UserAuthProvider() {
    // Cek apakah sudah ada token tersimpan saat app dibuka
    _checkStoredToken();
  }

  /// Cek token tersimpan di SharedPreferences dan validasi ke backend
  Future<void> _checkStoredToken() async {
    _isCheckingAuth = true;
    notifyListeners();

    try {
      final token = await ApiService.getToken();
      if (token != null) {
        // Validasi token dengan memanggil /auth/me
        final response = await ApiService.get('/auth/me');
        if (response.statusCode == 200) {
          final data = ApiService.parseResponse(response);
          _currentUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
          debugPrint('✅ Token valid, user: ${_currentUser!.email}');
        } else {
          // Token tidak valid, hapus
          await ApiService.clearToken();
          debugPrint('⚠️ Token invalid, melakukan logout');
        }
      }
    } catch (e) {
      debugPrint('❌ Error checking token: $e');
      await ApiService.clearToken();
    } finally {
      _isCheckingAuth = false;
      notifyListeners();
    }
  }

  /// Register user baru
  /// POST /auth/register → simpan token → set currentUser
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.postPublic('/auth/register', {
        'name': name,
        'email': email,
        'password': password,
      });

      final data = ApiService.parseResponse(response);
      await ApiService.saveToken(data['token'] as String);
      _currentUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      debugPrint('✅ Register berhasil: ${_currentUser!.email}');
      notifyListeners();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      rethrow;
    }
  }

  /// Login user
  /// POST /auth/login → simpan token → set currentUser
  Future<void> login({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.postPublic('/auth/login', {
        'email': email,
        'password': password,
      });

      final data = ApiService.parseResponse(response);
      await ApiService.saveToken(data['token'] as String);

      // Ambil data user lengkap (termasuk profil)
      final meResponse = await ApiService.get('/auth/me');
      final meData = ApiService.parseResponse(meResponse);
      _currentUser = UserModel.fromJson(meData['user'] as Map<String, dynamic>);
      debugPrint('✅ Login berhasil: ${_currentUser!.email}');
      notifyListeners();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      rethrow;
    }
  }

  /// Logout: hapus token dan reset state
  Future<void> signOut() async {
    await ApiService.clearToken();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
    debugPrint('✅ Logout berhasil');
  }

  /// Update data user lokal setelah profil diupdate
  void updateLocalUser(UserModel updatedUser) {
    _currentUser = updatedUser;
    notifyListeners();
  }
}
