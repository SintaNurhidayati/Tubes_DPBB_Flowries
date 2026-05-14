import 'package:flutter/material.dart';
import '../services/review_service.dart';
import '../services/cart_service.dart';

class DetailProdukPage extends StatefulWidget {
  final Map<String, dynamic>? product;
  
  const DetailProdukPage({super.key, this.product});

  @override
  State<DetailProdukPage> createState() => _DetailProdukPageState();
}

class _DetailProdukPageState extends State<DetailProdukPage> {
  final ReviewService _reviewService = ReviewService();
  final CartService _cartService = CartService();
  Map<String, dynamic>? _product;
  String _productId = '';
  List<Map<String, dynamic>> _reviews = [];

  @override
  void initState() {
    super.initState();
    
    // Set product dari widget parameter
    if (widget.product != null) {
      _product = widget.product;
      _productId = _product?['id'] ?? '';
      _reviews = _reviewService.getReviewsByProductId(_productId);
    } else {
      // Jika tidak ada product, pop halaman
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pop(context);
        }
      });
    }
  }

  double _getAverageRating() {
    if (_reviews.isEmpty) return 0;
    final sum = _reviews.fold<double>(
      0,
      (sum, review) => sum + (review['rating'] as int).toDouble(),
    );
    return sum / _reviews.length;
  }

  @override
  Widget build(BuildContext context) {
    // Safety check jika _product belum ada
    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Produk'), centerTitle: true),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk'), centerTitle: true),
      body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image
                  Container(
                    width: double.infinity,
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.pink.shade100,
                      image: DecorationImage(
                        image: AssetImage(
                          _product?['image'] ?? 'assets/images/flower1.png',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // Product Info
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _product?['nama'] ?? 'Produk',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Rating
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_getAverageRating().toStringAsFixed(1)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '(${_reviews.length} ulasan)',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        // Price
                        Text(
                          'Rp ${((_product?['harga'] ?? 0) / 1000).toStringAsFixed(0)}K',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.pink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Stock Info
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: (_product?['stok'] ?? 0) > 0
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            (_product?['stok'] ?? 0) > 0
                                ? 'Stok: ${_product?['stok']} tersedia'
                                : 'Stok Habis',
                            style: TextStyle(
                              color: (_product?['stok'] ?? 0) > 0
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Description
                        const Text(
                          'Deskripsi Produk',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _product?['deskripsi'] ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 25),
                        // Buy Buttons - Keranjang & Checkout
                        Row(
                          children: [
                            // Tombol Masukkan ke Keranjang
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  if (_product != null) {
                                    _cartService.addToCart(_product!);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${_product?['nama']} ditambahkan ke keranjang',
                                        ),
                                        backgroundColor: Colors.green,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.shopping_cart),
                                label: const Text('Keranjang'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.pink.shade300,
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Tombol Checkout Langsung
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  if (_product != null) {
                                    // Tambah ke keranjang terlebih dahulu
                                    _cartService.addToCart(_product!);
                                    // Lalu langsung ke halaman pembayaran dengan arguments
                                    Navigator.pushNamed(
                                      context,
                                      '/pembayaran',
                                      arguments: {
                                        'id': _product!['id'],
                                        'nama': _product!['nama'],
                                        'harga': _product!['harga'],
                                        'image': _product!['image'] ?? 'assets/images/flower1.png',
                                      },
                                    );
                                  }
                                },
                                icon: const Icon(Icons.credit_card),
                                label: const Text('Checkout'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.pink,
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                        // Reviews Section
                        const Text(
                          'Ulasan Pelanggan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        _reviews.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.rate_review_outlined,
                                      size: 50,
                                      color: Colors.grey[300],
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Belum ada ulasan',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _reviews.length,
                                itemBuilder: (context, index) {
                                  final review = _reviews[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 15),
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[50],
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.grey[200]!,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Reviewer Info
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              review['customer'] ?? 'Anonymous',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            if (review['verified'] == true)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.green.shade100,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: const Text(
                                                  'Verified',
                                                  style: TextStyle(
                                                    color: Colors.green,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        // Rating Stars
                                        Row(
                                          children: [
                                            ...List.generate(
                                              5,
                                              (i) => Icon(
                                                i < (review['rating'] ?? 0)
                                                    ? Icons.star
                                                    : Icons.star_outline,
                                                color: Colors.amber,
                                                size: 16,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              review['date'] ?? '',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        // Review Comment
                                        Text(
                                          review['comment'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            height: 1.5,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
