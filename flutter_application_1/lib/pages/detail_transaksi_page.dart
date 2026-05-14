import 'package:flutter/material.dart';
import '../services/transaction_service.dart';
import '../services/review_service.dart';

class DetailTransaksiPage extends StatefulWidget {
  const DetailTransaksiPage({super.key});

  @override
  State<DetailTransaksiPage> createState() => _DetailTransaksiPageState();
}

class _DetailTransaksiPageState extends State<DetailTransaksiPage> {
  final TransactionService _transactionService = TransactionService();
  final ReviewService _reviewService = ReviewService();
  
  Map<String, dynamic>? _transaction;
  List<Map<String, dynamic>> _reviews = [];

  @override
  void initState() {
    super.initState();
    _transactionService.initialize();
    
    // Extract transaction ID from arguments
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        final transactionId = args['transactionId'] as String?;
        if (transactionId != null) {
          _loadTransaction(transactionId);
        }
      }
    });
  }

  void _loadTransaction(String transactionId) {
    try {
      final transaction = _transactionService.transactions.firstWhere(
        (t) => t['id'] == transactionId,
        orElse: () => {},
      );

      if (transaction.isNotEmpty) {
        _transaction = transaction;
        
        // Load reviews for all products in this transaction
        final itemsArray = transaction['itemsArray'] as List?;
        if (itemsArray != null) {
          for (var item in itemsArray) {
            final productId = item['id'].toString();
            final reviews = _reviewService.getReviewsByProductId(productId);
            _reviews.addAll(reviews);
          }
        }
        
        setState(() {});
      }
    } catch (e) {
      print('Error loading transaction: $e');
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'selesai':
        return Colors.green;
      case 'diproses':
        return Colors.orange;
      case 'menunggu':
        return Colors.blue;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_transaction == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail Transaksi'),
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final itemsArray = _transaction!['itemsArray'] as List?;
    final reviewAdded = _transaction!['reviewAdded'] ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transaction Info Header
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                border: Border.all(color: Colors.blue[200]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ID: ${_transaction!['id']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(_transaction!['status']).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _transaction!['status'],
                          style: TextStyle(
                            color: _getStatusColor(_transaction!['status']),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tanggal: ${_transaction!['tanggal'] ?? 'N/A'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Metode: ${_transaction!['metode'] ?? 'N/A'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Detail Produk Section
            const Text(
              'Detail Produk',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            // Products Table
            if (itemsArray != null && itemsArray.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  border: TableBorder.all(color: Colors.grey[300]!),
                  children: [
                    // Header Row
                    TableRow(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                      ),
                      children: [
                        _buildTableCell('Nama Produk', isHeader: true),
                        _buildTableCell('Jumlah', isHeader: true),
                        _buildTableCell('Harga', isHeader: true),
                        _buildTableCell('Subtotal', isHeader: true),
                        _buildTableCell('Warna', isHeader: true),
                        _buildTableCell('Jenis Kertas', isHeader: true),
                        _buildTableCell('Ukuran', isHeader: true),
                      ],
                    ),
                    // Product Rows
                    ...itemsArray.map((item) {
                      final harga = item['harga'] ?? 0;
                      final quantity = item['quantity'] ?? 1;
                      final subtotal = harga * quantity;
                      
                      return TableRow(
                        children: [
                          _buildTableCell(item['nama'] ?? 'N/A'),
                          _buildTableCell(quantity.toString()),
                          _buildTableCell('Rp ${harga.toStringAsFixed(0)}'),
                          _buildTableCell('Rp ${subtotal.toStringAsFixed(0)}'),
                          _buildTableCell('-'),
                          _buildTableCell('-'),
                          _buildTableCell('-'),
                        ],
                      );
                    }).toList(),
                  ],
                ),
              )
            else
              const Text('Tidak ada produk'),
            
            const SizedBox(height: 20),

            // Aksi Section (Tombol Tambah Ulasan)
            const Text(
              'Aksi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            if (_transaction!['status'] == 'selesai' && !reviewAdded)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/tambah-ulasan', arguments: {
                      'transactionId': _transaction!['id'],
                      'items': _transaction!['items'],
                      'itemsArray': _transaction!['itemsArray'],
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Tambah Ulasan',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              )
            else if (reviewAdded)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green[700]),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Ulasan sudah dikirim',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Ulasan dapat diberikan setelah pesanan selesai',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ),
            
            const SizedBox(height: 20),

            // Ulasan Anda Section (tampil hanya jika reviewAdded = true)
            if (reviewAdded && _reviews.isNotEmpty) ...[
              const Text(
                'Ulasan Anda',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ..._reviews.map((review) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Rating: ',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          ...List.generate(5, (index) {
                            return Icon(
                              Icons.star,
                              color: index < (review['rating'] ?? 0)
                                  ? Colors.amber
                                  : Colors.grey[300],
                              size: 18,
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        review['ulasan'] ?? 'N/A',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tanggal: ${review['tanggal'] ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],

            // Transaction Total
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Transaksi:',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Rp ${_transaction!['total'].toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          fontSize: isHeader ? 13 : 12,
        ),
      ),
    );
  }
}
