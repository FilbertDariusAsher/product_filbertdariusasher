import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/product_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Product>> _productsFuture;
  bool _filterElectronics = false;

  @override
  void initState() {
    super.initState();
    _productsFuture = ApiService().getAllProducts();
  }

  void _toggleFilter() {
    setState(() {
      _filterElectronics = !_filterElectronics;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Filbert Store',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color.fromARGB(255, 79, 171, 246),
        actions: [
          IconButton(
            icon: Icon(
              _filterElectronics ? Icons.filter_alt : Icons.filter_alt_outlined,
            ),
            onPressed: _toggleFilter,
            tooltip: _filterElectronics ? 'Hapus filter' : 'Filter electronics',
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final products = snapshot.data ?? [];
          final displayProducts = _filterElectronics
              ? products
                    .where((p) => p.category.toLowerCase() == 'electronics')
                    .toList()
              : products;

          if (displayProducts.isEmpty) {
            return const Center(child: Text('Tidak ada produk'));
          }

          return ListView.builder(
            itemCount: displayProducts.length,
            itemBuilder: (context, index) {
              final product = displayProducts[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          product.image,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.broken_image),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.category.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.blueAccent,
                                fontSize: 12,
                                letterSpacing: 0.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              product.getShortTitle(),
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${product.price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: product.isExpensive
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: product.isExpensive
                                    ? Colors.red
                                    : Colors.black87,
                              ),
                            ),
                            const SizedBox(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '⭐${product.rating.rate.toStringAsFixed(1)}',
                                ),
                                const SizedBox(width: 2),
                                Text('(${product.rating.count})'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
// Pertanyaan Analisis :
// 1. Jelaskan alur data dari ApiService hingga tampil di ListView.
// Alur data:
//    1. Inisialisasi: _productsFuture dipersiapkan melalui ApiService().getAllProducts() di initState.
//    2. ApiService melakukan http.get ke https://fakestoreapi.com/products dan parsing JSON ke List<Product>.
//    3. FutureBuilder mendengarkan _productsFuture dan merespon berbagai state (waiting, error, done).
//    4. Jika data sudah terkumpul (snapshot.hasData), data produk ditampung dalam "products".
//    5. Jika filter aktif (_filterElectronics=true), data diproses dengan .where() lalu .toList() pada displayProducts.
//    6. ListView.builder membuat setiap kartu (Card) untuk setiap item di displayProducts.
//    7. Widget menampilkan judul, harga, kategori, rating, dan gambar produk.
//2. Mengapa kita perlu memisahkan list data asli dan list data yang ditampilkan saat melakukan filter?x
//   Perlu memisahkan list data asli (products) dan list data yang ditampilkan (displayProducts) untuk menjaga integritas data asli. 
//   Dengan cara ini, dapat dengan mudah mengaktifkan atau menonaktifkan filter tanpa kehilangan data asli. 


