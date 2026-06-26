import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

/// Provider untuk consumed records (produk yang sudah dikonsumsi).
/// Menggantikan Firestore collection 'consumedProducts' dengan REST API /consumed.
class ConsumedProductProvider with ChangeNotifier {
  List<ScanRecord> _consumedProducts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ScanRecord> get consumedProducts => _consumedProducts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // =============================================
  // COMPUTED GETTERS
  // =============================================

  /// Produk yang dikonsumsi hari ini
  List<ScanRecord> get todayProducts {
    final today = DateTime.now();
    return _consumedProducts.where((p) {
      final consumed = p.consumedAt;
      if (consumed == null) return false;
      return consumed.year == today.year &&
          consumed.month == today.month &&
          consumed.day == today.day;
    }).toList();
  }

  /// Total gula per hari selama 7 hari terakhir (untuk grafik tren)
  List<double> get weeklySugar {
    final now = DateTime.now();
    List<double> sugarList = [];

    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final dailyProducts = _consumedProducts.where((p) {
        final consumed = p.consumedAt;
        if (consumed == null) return false;
        return consumed.year == day.year &&
            consumed.month == day.month &&
            consumed.day == day.day;
      }).toList();

      final dailySugar = dailyProducts.fold<double>(0, (sum, p) => sum + p.gula);
      sugarList.add(dailySugar);
    }
    return sugarList;
  }

  /// Total nutrisi hari ini
  Map<String, double> getTodayNutrition() {
    double totalKalori = 0;
    double totalGula = 0;
    double totalGaram = 0;
    double totalLemak = 0;
    double totalProtein = 0;
    double totalSerat = 0;
    double totalKarbo = 0;

    for (final product in todayProducts) {
      totalKalori += product.kalori;
      totalGula += product.gula;
      totalGaram += product.garam;
      totalLemak += product.lemak;
      totalProtein += product.protein;
      totalSerat += product.serat;
      totalKarbo += product.karbo;
    }

    return {
      'kalori': totalKalori,
      'gula': totalGula,
      'garam': totalGaram,
      'lemak': totalLemak,
      'protein': totalProtein,
      'serat': totalSerat,
      'karbo': totalKarbo,
    };
  }

  // =============================================
  // DATA FETCHING
  // =============================================

  /// Ambil semua consumed records (GET /consumed)
  Future<void> fetchConsumedProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/consumed?limit=50');
      final data = ApiService.parseResponse(response);
      _consumedProducts = (data['records'] as List<dynamic>)
          .map((r) => ScanRecord.fromJson(r as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ Error fetching consumed products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Ambil consumed records hari ini (GET /consumed?date=today)
  Future<void> fetchTodayConsumedProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/consumed?date=today&limit=50');
      final data = ApiService.parseResponse(response);
      final todayRecords = (data['records'] as List<dynamic>)
          .map((r) => ScanRecord.fromJson(r as Map<String, dynamic>))
          .toList();

      // Update hanya data hari ini, pertahankan sisanya
      _consumedProducts.removeWhere((p) {
        final consumed = p.consumedAt;
        if (consumed == null) return false;
        final today = DateTime.now();
        return consumed.year == today.year &&
            consumed.month == today.month &&
            consumed.day == today.day;
      });
      _consumedProducts.addAll(todayRecords);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ Error fetching today products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Ambil consumed records 7 hari terakhir (GET /consumed?date=week)
  Future<void> fetchWeeklyConsumedProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/consumed?date=week&limit=50');
      final data = ApiService.parseResponse(response);
      _consumedProducts = (data['records'] as List<dynamic>)
          .map((r) => ScanRecord.fromJson(r as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ Error fetching weekly products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // =============================================
  // MUTATIONS
  // =============================================

  /// Pindahkan scan_record ke consumed_records (POST /consumed/:scanId)
  /// Alur 2-tahap: Scan record dihapus dari history, masuk ke consumed.
  Future<ScanRecord?> moveProductToConsumed(
    String scanId, {
    Function? onMoved,
  }) async {
    try {
      final response = await ApiService.post('/consumed/$scanId', {});
      final data = ApiService.parseResponse(response);
      final consumedRecord =
          ScanRecord.fromJson(data['consumed'] as Map<String, dynamic>);

      // Tambahkan ke list lokal
      _consumedProducts.insert(0, consumedRecord);

      if (onMoved != null) onMoved();
      notifyListeners();
      return consumedRecord;
    } on ApiException catch (e) {
      debugPrint('❌ Error moving to consumed: $e');
      rethrow;
    }
  }

  /// Hapus consumed record (DELETE /consumed/:id)
  Future<void> deleteConsumedProduct(String recordId) async {
    try {
      final response = await ApiService.delete('/consumed/$recordId');
      ApiService.parseResponse(response);

      _consumedProducts.removeWhere((p) => p.id == recordId);
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('❌ Error deleting consumed product: $e');
      rethrow;
    }
  }

  /// Clear local data (untuk logout)
  void clearData() {
    _consumedProducts = [];
    _errorMessage = null;
    notifyListeners();
  }
}