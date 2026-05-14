import 'package:flutter/material.dart';
import '../services/transaction_service.dart';
import '../services/review_service.dart';
import '../services/product_service.dart';

class TambahUlasanPage extends StatefulWidget {
  const TambahUlasanPage({super.key});

  @override
  State<TambahUlasanPage> createState() => _TambahUlasanPageState();
}

class _TambahUlasanPageState extends State<TambahUlasanPage> {
  final TransactionService _transactionService = TransactionService();
  final ReviewService _reviewService = ReviewService();
  final ProductService _productService = ProductService();
  
  String _transactionId = '';
  String _itemsString = '';
  List<Map<String, dynamic>> _products = [];
  bool _reviewAlreadySubmitted = false;

  @override
  void initState() {
    super.initState();
    _transactionService.initialize();
    
    // Test dengan hardcoded data dulu untuk pastikan form muncul
    _products = [
      {
        'id': '1',
        'nama': 'Bunga Mawar Merah',
        'harga': 150000,
        'quantity': 2,
        'image': 'assets/images/flower1.png',
        'rating': 5,
        'comment': '',
      },
      {
        'id': '2',
        'nama': 'Bunga Tulip Kuning',
        'harga': 120000,
        'quantity': 1,
        'image': 'assets/images/flower2.png',
        'rating': 5,
        'comment': '',
      },
    ];
    
    // Extract arguments
    Future.delayed(Duration.zero, () {
      if (mounted) {
        final args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        if (args != null) {
          _transactionId = args['transactionId'] ?? '';
          _itemsString = args['items'] ?? '';
          print('Got transactionId: $_transactionId');
          
          // Check if review already submitted
          _checkIfReviewAlreadySubmitted();
          
          // Load actual data dari transaction
          _loadProductsFromTransactionService();
        }
        setState(() {});
      }
    });
  }

  void _loadProductsFromTransactionService() {
    print('\n=== Loading products for transaction: $_transactionId ===');
    
    if (_transactionId.isEmpty) {
      print('❌ transactionId is empty');
      return;
    }

    try {
      final transaction = _transactionService.transactions.firstWhere(
        (t) => t['id'] == _transactionId,
        orElse: () => {},
      );

      if (transaction.isEmpty) {
        print('❌ Transaction $_transactionId not found');
        return;
      }

      final itemsArray = transaction['itemsArray'] as List?;
      if (itemsArray == null || itemsArray.isEmpty) {
        print('❌ No items in transaction');
        return;
      }

      print('✅ Found ${itemsArray.length} items');
      
      _products = itemsArray.map((item) {
        final product = {
          'id': item['id'].toString(),
          'nama': item['nama'].toString(),
          'harga': item['harga'],
          'quantity': item['quantity'],
          'image': item['image'] ?? 'assets/images/flower1.png',
          'rating': 5,
          'comment': '',
        };
        print('   - ${product['nama']}');
        return product;
      }).toList();
      
      print('✅ Successfully loaded products\n');
    } catch (e) {
      print('❌ Error: $e\n');
    }
  }


  void _submitReviews() {
    // Cek apakah ada produk untuk diulas
    if (_products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada produk untuk diulas'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validasi semua ulasan sudah diisi
    bool isValid = true;
    for (var product in _products) {
      if (product['comment'].isEmpty) {
        isValid = false;
        break;
      }
    }

    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua ulasan harus diisi')),
      );
      return;
    }

    // Simpan setiap review ke review service
    for (var product in _products) {
      _reviewService.addReview(
        product['id'],
        'Pembeli',
        product['rating'],
        product['comment'],
      );
    }

    // Tandai transaksi sudah ada ulasan
    _transactionService.updateReviewStatus(_transactionId, true);

    // Show success dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✓ Ulasan Berhasil Disimpan'),
        content: const Text('Terima kasih atas ulasan Anda! Ulasan akan ditampilkan di halaman produk.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/riwayat');
            },
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  void _loadProductsFromTransaction() {
    print('DEBUG: _loadProductsFromTransaction (refresh) called');
    _products.clear();
    _loadProductsFromTransactionService();
    setState(() {});
    if (_products.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ Loaded ${_products.length} products'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✗ Failed to load products'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _checkIfReviewAlreadySubmitted() {
    if (_transactionId.isEmpty) return;

    try {
      final transaction = _transactionService.transactions.firstWhere(
        (t) => t['id'] == _transactionId,
        orElse: () => {},
      );

      if (transaction.isNotEmpty) {
        final status = transaction['status'] ?? '';
        final reviewAdded = transaction['reviewAdded'] ?? false;
        
        if (status == 'selesai' && reviewAdded == true) {
          _reviewAlreadySubmitted = true;
          print('✓ Review already submitted for this transaction');
        }
      }
    } catch (e) {
      print('Error checking review status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Ulasan'),
        centerTitle: true,
      ),
      body: _reviewAlreadySubmitted
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 80,
                      color: Colors.green[600],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Ulasan Sudah Dikirim',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Anda sudah memberikan ulasan untuk transaksi ini.\nUlasan tidak dapat diubah setelah dikirim.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () => Navigator.pushReplacementNamed(
                        context,
                        '/riwayat',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        'Kembali ke Riwayat',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Transaction Info
                  if (_transactionId.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Transaksi: $_transactionId',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _itemsString,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Products to review
                  const Text(
                    'Berikan ulasan untuk produk berikut:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
            if (_products.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tidak ada produk untuk diulas',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Transaction ID: $_transactionId',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[400],
                        ),
                      ),
                      Text(
                        'Items: $_itemsString',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadProductsFromTransaction,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Muat Ulang Data'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._products.map((product) => Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['nama'] ?? product['name'] ?? 'Produk',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Rating
                        Row(
                          children: [
                            const Text('Rating: '),
                            const SizedBox(width: 8),
                            Row(
                              children: List.generate(5, (index) {
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      product['rating'] = index + 1;
                                    });
                                  },
                                  child: Icon(
                                    Icons.star,
                                    color: index < product['rating']
                                        ? Colors.amber
                                        : Colors.grey[300],
                                    size: 24,
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Comment
                        TextField(
                          maxLines: 3,
                          onChanged: (value) {
                            product['comment'] = value;
                          },
                          decoration: InputDecoration(
                            hintText: 'Tulis ulasan Anda...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
                  const SizedBox(height: 20),
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitReviews,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Kirim Ulasan',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
