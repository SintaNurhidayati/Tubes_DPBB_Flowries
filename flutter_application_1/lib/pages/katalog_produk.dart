import 'package:flutter/material.dart';
import '../widgets/custom_navbar.dart';
import '../services/product_service.dart';

class KatalogProduk extends StatefulWidget {
  const KatalogProduk({super.key});

  @override
  State<KatalogProduk> createState() => _KatalogProdukState();
}

class _KatalogProdukState extends State<KatalogProduk> {
  int _currentNavIndex = 1;
  final ProductService _productService = ProductService();

  @override
  void initState() {
    super.initState();
    _productService.productsNotifier.addListener(_onProductsChanged);
  }

  @override
  void dispose() {
    _productService.productsNotifier.removeListener(_onProductsChanged);
    super.dispose();
  }

  void _onProductsChanged() {
    setState(() {});
  }

  // Dummy products data - pure Map
  List<Map<String, dynamic>> get products => _productService.products;

  String searchQuery = '';

  List<Map<String, dynamic>> get filteredProducts {
    if (searchQuery.isEmpty) return products;
    return products
        .where((p) =>
            p['nama'].toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }

  void _handleNavigation(int index) {
    setState(() {
      _currentNavIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/customer-home');
        break;
      case 1:
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/keranjang');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/riwayat');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/profil-pembeli');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Produk'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          // Products Grid
          Expanded(
            child: filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_florist_outlined,
                          size: 60,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        const Text('Produk tidak ditemukan'),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(15),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Product Image
                            Container(
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.pink.shade100,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(10),
                                ),
                                image: DecorationImage(
                                  image: AssetImage(product['image'] ?? 'assets/images/flower1.png'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            // Product Info
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product['nama'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.star,
                                                size: 12,
                                                color: Colors.amber),
                                            const SizedBox(width: 2),
                                            Text(
                                              '${product['rating']}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '(${product['jumlahUlasan']})',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Rp ${(product['harga'] / 1000).toStringAsFixed(0)}K',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.pink,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        // Detail Button
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pushNamed(
                                                context,
                                                '/detail-produk',
                                                arguments: product,
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.grey.shade200,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 6),
                                            ),
                                            child: const Text(
                                              'Detail',
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        // Keranjang Button
                                        // Expanded(
                                        //   child: ElevatedButton(
                                        //     onPressed: () {
                                        //       _cartService.addToCart(product);
                                        //       ScaffoldMessenger.of(context)
                                        //           .showSnackBar(
                                        //         SnackBar(
                                        //           content: Text(
                                        //             '${product['nama']} ditambahkan ke keranjang',
                                        //           ),
                                        //           duration: const Duration(
                                        //               seconds: 1),
                                        //         ),
                                        //       );
                                        //     },
                                        //     style: ElevatedButton.styleFrom(
                                        //       backgroundColor:
                                        //           Colors.pink,
                                        //       padding:
                                        //           const EdgeInsets.symmetric(
                                        //               vertical: 6),
                                        //     ),
                                        //     child: const Text(
                                        //       'Keranjang',
                                        //       style: TextStyle(
                                        //         color: Colors.white,
                                        //         fontSize: 11,
                                        //       ),
                                        //     ),
                                        //   ),
                                        // ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: CustomNavBar(
        currentIndex: _currentNavIndex,
        onIndexChanged: _handleNavigation,
      ),
    );
  }
}
