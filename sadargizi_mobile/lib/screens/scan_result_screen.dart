import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:project_capstone_1/models/product_model.dart';
import 'package:project_capstone_1/providers/product_provider.dart';
import 'package:project_capstone_1/screens/list_product_screen.dart';

class ScanResultScreen extends StatefulWidget {
  final String localImagePath;   // Path lokal untuk preview gambar
  final ScanRecord scanRecord;   // Data dari response backend POST /scan

  const ScanResultScreen({
    super.key,
    required this.localImagePath,
    required this.scanRecord,
  });

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  bool _isLoading = false;

  Color _getBackgroundColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'A':
        return const Color.fromARGB(255, 44, 87, 45);
      case 'B':
        return const Color.fromARGB(255, 147, 202, 142);
      case 'C':
        return Colors.orange.shade200;
      case 'D':
        return const Color.fromARGB(255, 160, 71, 71);
      case 'E':
        return const Color.fromARGB(255, 139, 0, 0);
      default:
        return Colors.grey.shade300;
    }
  }

  String _getNutriGradeImage(String grade) {
    switch (grade.toUpperCase()) {
      case 'A':
        return 'assets/images/nutri_grade_labels/A-nutri-grade.png';
      case 'B':
        return 'assets/images/nutri_grade_labels/B-nutri-grade.png';
      case 'C':
        return 'assets/images/nutri_grade_labels/C-nutri-grade.png';
      case 'D':
        return 'assets/images/nutri_grade_labels/D-nutri-grade.png';
      default:
        return 'assets/images/nutri_grade_labels/B-nutri-grade.png';
    }
  }

  /// Simpan scan ke history produk (provider lokal)
  /// Scan sudah tersimpan di backend saat POST /scan dipanggil.
  /// Ini hanya menambah ke list lokal agar langsung tampil.
  void _addToProductList() {
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    productProvider.addScannedRecord(widget.scanRecord);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Produk berhasil disimpan ke daftar scan!"),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ListProductScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.scanRecord;
    final bgColor = _getBackgroundColor(record.nutriScore);
    final nutriImage = _getNutriGradeImage(record.nutriScore);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          'HASIL SCAN',
          style: TextStyle(
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.black87,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: const Offset(2, 3),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image Preview (gambar lokal dari kamera/galeri)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(widget.localImagePath),
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 150,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.image_not_supported,
                                  size: 50, color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Nutri Grade & Scan Date
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              nutriImage,
                              height: 60,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Text(
                                'Grade: ${record.nutriScore}',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Scanned at: ${_formatDate(record.scannedAt)}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(thickness: 1),
                        const SizedBox(height: 8),

                        // Nutrisi Table
                        const Text(
                          'Informasi Nilai Gizi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        _nutriRow('Kalori', '${record.kalori.toStringAsFixed(1)} kkal'),
                        _nutriRow('Karbohidrat', '${record.karbo.toStringAsFixed(1)} g'),
                        _nutriRow('Protein', '${record.protein.toStringAsFixed(1)} g'),
                        _nutriRow('Lemak', '${record.lemak.toStringAsFixed(1)} g'),
                        _nutriRow('Gula', '${record.gula.toStringAsFixed(1)} g'),
                        _nutriRow('Serat', '${record.serat.toStringAsFixed(1)} g'),
                        _nutriRow('Garam/Natrium', '${record.garam.toStringAsFixed(1)} mg'),

                        const SizedBox(height: 20),
                        const Divider(thickness: 1),
                        const SizedBox(height: 12),

                        // Action Button
                        Center(
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _addToProductList,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6B7B48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 40, vertical: 14),
                            ),
                            child: const Text(
                              "Tambah ke Daftar",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _nutriRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 14, color: Colors.black87)),
          Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}