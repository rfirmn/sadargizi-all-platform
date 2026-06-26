import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

/// Provider untuk daftar scan records (produk yang belum dikonsumsi).
/// Menggantikan Firestore collection 'products' dengan REST API GET /history.
class ProductProvider with ChangeNotifier {
  List<ScanRecord> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ScanRecord> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Ambil semua scan records milik user (GET /history)
  Future<void> fetchProductsByUser() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/history?limit=50');
      final data = ApiService.parseResponse(response);
      final records = (data['records'] as List<dynamic>)
          .map((r) => ScanRecord.fromJson(r as Map<String, dynamic>))
          .toList();

      _products = records;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ Error fetching products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tambahkan scan record baru ke list lokal (setelah POST /scan berhasil)
  void addScannedRecord(ScanRecord record) {
    _products.insert(0, record);
    notifyListeners();
  }

  /// Hapus scan record (DELETE /history/:id)
  Future<void> deleteProduct(String recordId) async {
    try {
      final response = await ApiService.delete('/history/$recordId');
      ApiService.parseResponse(response); // throw jika error

      _products.removeWhere((p) => p.id == recordId);
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('❌ Error deleting product: $e');
      rethrow;
    }
  }

  /// Hapus semua history (DELETE /history)
  Future<void> clearAllHistory() async {
    try {
      final response = await ApiService.delete('/history');
      ApiService.parseResponse(response);

      _products.clear();
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('❌ Error clearing history: $e');
      rethrow;
    }
  }

  /// Hapus record dari list lokal (setelah dipindah ke consumed)
  void removeFromLocal(String recordId) {
    _products.removeWhere((p) => p.id == recordId);
    notifyListeners();
  }

  void clearData() {
    _products = [];
    _errorMessage = null;
    notifyListeners();
  }
}
