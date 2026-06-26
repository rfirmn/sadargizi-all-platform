/// Model untuk produk hasil scan (sebelum dikonsumsi)
/// dan consumed record (setelah dikonsumsi).
/// Seluruh data berasal dari REST API backend, bukan Firestore.
class ScanRecord {
  final String id;       // UUID dari backend
  final double kalori;
  final double gula;
  final double garam;
  final double lemak;
  final double karbo;
  final double protein;
  final double serat;
  final String nutriScore; // 'A' | 'B' | 'C' | 'D' | 'E'
  final String? imagePath; // nama file di server (tanpa base URL)
  final DateTime scannedAt;
  final DateTime? consumedAt; // null jika belum dikonsumsi

  ScanRecord({
    required this.id,
    required this.kalori,
    required this.gula,
    required this.garam,
    required this.lemak,
    required this.karbo,
    required this.protein,
    required this.serat,
    required this.nutriScore,
    this.imagePath,
    required this.scannedAt,
    this.consumedAt,
  });

  /// Buat dari response JSON API (GET /history atau GET /scan/:id)
  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    return ScanRecord(
      id: json['id'] as String,
      kalori: _toDouble(json['kalori']),
      gula: _toDouble(json['gula']),
      garam: _toDouble(json['garam']),
      lemak: _toDouble(json['lemak']),
      karbo: _toDouble(json['karbo']),
      protein: _toDouble(json['protein']),
      serat: _toDouble(json['serat']),
      nutriScore: json['nutri_score'] as String? ?? 'C',
      imagePath: json['image_path'] as String?,
      scannedAt: _parseDateTime(json['scanned_at'] ?? json['date']),
      consumedAt: json['consumed_at'] != null
          ? _parseDateTime(json['consumed_at'])
          : null,
    );
  }

  /// Buat dari response POST /scan (structure berbeda — data ada di nutritionData)
  factory ScanRecord.fromScanResponse(Map<String, dynamic> json) {
    final nutrition = json['totalNutrients'] as Map<String, dynamic>? ??
        json['nutritionData'] as Map<String, dynamic>? ??
        {};
    return ScanRecord(
      id: json['id'] as String,
      kalori: _toDouble(nutrition['kalori']),
      gula: _toDouble(nutrition['gula']),
      garam: _toDouble(nutrition['garam']),
      lemak: _toDouble(nutrition['lemak']),
      karbo: _toDouble(nutrition['karbo']),
      protein: _toDouble(nutrition['protein']),
      serat: _toDouble(nutrition['serat']),
      nutriScore: json['nutriScore'] as String? ?? 'C',
      imagePath: json['imagePath'] as String?,
      scannedAt: DateTime.now(),
      consumedAt: null,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  /// Full URL gambar untuk ditampilkan di UI
  String imageUrl(String baseUrl) {
    if (imagePath == null || imagePath!.isEmpty) return '';
    return '$baseUrl/uploads/$imagePath';
  }
}
