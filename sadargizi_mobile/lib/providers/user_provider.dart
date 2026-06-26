import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../providers/user_auth_provider.dart';
import '../services/api_service.dart';

/// Provider untuk manajemen profil user (data kesehatan).
/// Menggantikan Firestore real-time stream dengan REST API calls.
class UserProvider with ChangeNotifier {
  final UserAuthProvider _authProvider;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Ambil data user dari auth provider (single source of truth)
  UserModel? get userProfile => _authProvider.currentUser;
  bool get isProfileLoaded => userProfile != null;

  UserProvider(this._authProvider) {
    // Listen ke perubahan auth state
    _authProvider.addListener(_handleAuthChange);
  }

  void _handleAuthChange() {
    notifyListeners();
  }

  /// Refresh profil user dari backend (GET /auth/me)
  Future<void> fetchProfile() async {
    if (!_authProvider.isLoggedIn) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/auth/me');
      final data = ApiService.parseResponse(response);
      final updatedUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      _authProvider.updateLocalUser(updatedUser);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ Error fetching profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update profil kesehatan user (PUT /auth/profile)
  Future<void> updateProfile({
    String? gender,
    DateTime? birthDate,
    double? heightCm,
    double? weightKg,
    String? activity,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final profileData = UserProfile(
        gender: gender,
        birthDate: birthDate,
        heightCm: heightCm,
        weightKg: weightKg,
        activity: activity,
      );

      final response = await ApiService.put('/auth/profile', profileData.toJson());
      ApiService.parseResponse(response); // throw jika error

      // Refresh data user dari backend agar sinkron
      await fetchProfile();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ Error updating profile: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authProvider.removeListener(_handleAuthChange);
    super.dispose();
  }
}
