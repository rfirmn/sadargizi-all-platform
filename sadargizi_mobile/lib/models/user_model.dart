/// Model untuk data user (auth + profil kesehatan).
/// Menggabungkan UserModel dan UserProfile (Firestore) menjadi satu model
/// yang berbasis REST API response dari backend.
class UserModel {
  final int id;
  final String name;
  final String email;
  final DateTime? createdAt;
  final UserProfile profile;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.createdAt,
    required this.profile,
  });

  /// Buat dari response GET /auth/me
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      profile: UserProfile.fromJson(
        json['profile'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    UserProfile? profile,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt,
      profile: profile ?? this.profile,
    );
  }
}

/// Data profil kesehatan user (dari tabel user_profiles di backend)
class UserProfile {
  final String? gender;      // "Laki-laki" | "Perempuan"
  final DateTime? birthDate;
  final double? heightCm;
  final double? weightKg;
  final String? activity;    // "Sedentari" | "Ringan" | "Sedang" | "Berat" | "Sangat Berat"
  final bool isProfileComplete;

  UserProfile({
    this.gender,
    this.birthDate,
    this.heightCm,
    this.weightKg,
    this.activity,
    this.isProfileComplete = false,
  });

  /// Profil kosong (default sebelum user mengisi)
  factory UserProfile.empty() => UserProfile(isProfileComplete: false);

  /// Buat dari JSON response API
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      gender: json['gender'] as String?,
      birthDate: json['birth_date'] != null
          ? DateTime.tryParse(json['birth_date'] as String)
          : null,
      heightCm: _toDoubleNullable(json['height_cm']),
      weightKg: _toDoubleNullable(json['weight_kg']),
      activity: json['activity'] as String?,
      isProfileComplete: json['is_profile_complete'] == 1 || json['is_profile_complete'] == true,
    );
  }

  /// Convert ke Map untuk request PUT /auth/profile
  Map<String, dynamic> toJson() {
    return {
      if (gender != null) 'gender': gender,
      if (birthDate != null)
        'birth_date': birthDate!.toIso8601String().split('T')[0], // YYYY-MM-DD
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (activity != null) 'activity': activity,
    };
  }

  static double? _toDoubleNullable(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
