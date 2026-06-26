import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:project_capstone_1/providers/consumed_products_provider.dart';
import 'package:project_capstone_1/providers/product_provider.dart';
import 'package:project_capstone_1/models/product_model.dart';
import 'package:project_capstone_1/services/api_service.dart';
import 'package:project_capstone_1/widgets/navbar_widget.dart';

// Alias agar nama file tetap sama (ListProductScreen)
typedef ListProductScreen = ProductListScreen;

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  Color getGradeColor(String grade) {
    switch (grade.toUpperCase()) {
      case "A":
        return Colors.green;
      case "B":
        return Colors.lightGreen;
      case "C":
        return Colors.orange;
      case "D":
        return Colors.red;
      case "E":
        return Colors.red.shade900;
      default:
        return Colors.grey;
    }
  }

  @override
  void initState() {
    super.initState();
    // Fetch scan records dari backend (GET /history) — tanpa UID, auth via JWT
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false)
          .fetchProductsByUser();
    });
  }

  List<String> _buildNutritionList(ScanRecord record) {
    return [
      'Gula: ${record.gula.toStringAsFixed(1)}g',
      'Garam: ${record.garam.toStringAsFixed(1)}mg',
      'Lemak: ${record.lemak.toStringAsFixed(1)}g',
      'Protein: ${record.protein.toStringAsFixed(1)}g',
      'Serat: ${record.serat.toStringAsFixed(1)}g',
      'Kalori: ${record.kalori.toStringAsFixed(1)}kkal',
      'Karbo: ${record.karbo.toStringAsFixed(1)}g',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBE19D),
      bottomNavigationBar: const CustomNavBar(selectedIndex: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              const Text(
                "Product List",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F1724),
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: Consumer<ProductProvider>(
                  builder: (context, productProvider, _) {
                    if (productProvider.isLoading) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF6B7B48)));
                    }

                    final userProducts = productProvider.products;

                    if (userProducts.isEmpty) {
                      return const Center(
                        child: Text("Belum ada produk yang discan."),
                      );
                    }

                    return SingleChildScrollView(
                      child: Column(
                        children: userProducts.map((record) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // GAMBAR PRODUK (dari backend uploads)
                                ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(18),
                                    bottomLeft: Radius.circular(18),
                                  ),
                                  child: record.imagePath != null &&
                                          record.imagePath!.isNotEmpty
                                      ? Image.network(
                                          record.imageUrl(ApiService.baseUrl),
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            width: 100,
                                            height: 100,
                                            color: Colors.grey.shade200,
                                            child: const Icon(
                                                Icons.image_not_supported),
                                          ),
                                        )
                                      : Container(
                                          width: 100,
                                          height: 100,
                                          color: Colors.grey.shade200,
                                          child: const Icon(
                                              Icons.image_not_supported),
                                        ),
                                ),

                                // INFO PRODUK
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Tanggal Scan
                                        Text(
                                          record.scannedAt
                                              .toLocal()
                                              .toString()
                                              .split(' ')[0],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 6),

                                        // Grade & Nutrisi
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // NUTRI-SCORE
                                            CircleAvatar(
                                              radius: 10,
                                              backgroundColor:
                                                  getGradeColor(record.nutriScore),
                                              child: Text(
                                                record.nutriScore,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 6),

                                            // NUTRISI
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: _buildNutritionList(
                                                      record)
                                                  .map((nutrient) => Text(
                                                        nutrient,
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ))
                                                  .toList(),
                                            ),
                                          ],
                                        ),

                                        // Tombol aksi
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            // DELETE
                                            IconButton(
                                              icon: const Icon(Icons.delete,
                                                  color: Colors.redAccent),
                                              onPressed: () async {
                                                await Provider.of<ProductProvider>(
                                                        context, listen: false)
                                                    .deleteProduct(record.id);
                                              },
                                            ),
                                            // KONSUMSI
                                            IconButton(
                                              icon: const Icon(
                                                  Icons.check_circle,
                                                  color: Colors.green),
                                              onPressed: () async {
                                                final consumedProvider =
                                                    Provider.of<ConsumedProductProvider>(
                                                        context,
                                                        listen: false);
                                                final productProvider =
                                                    Provider.of<ProductProvider>(
                                                        context, listen: false);

                                                // POST /consumed/:scanId — pindahkan ke consumed
                                                await consumedProvider
                                                    .moveProductToConsumed(
                                                  record.id,
                                                  onMoved: () {
                                                    // Hapus dari list lokal
                                                    productProvider
                                                        .removeFromLocal(
                                                            record.id);

                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                            'Produk berhasil ditandai sebagai dikonsumsi'),
                                                        backgroundColor:
                                                            Colors.green,
                                                        duration: Duration(
                                                            seconds: 2),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
