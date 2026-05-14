import 'package:flutter/material.dart';
import '../widgets/custom_navbar.dart';
import '../services/transaction_service.dart';

class RiwayatTransaksiPage extends StatefulWidget {
  const RiwayatTransaksiPage({super.key});

  @override
  State<RiwayatTransaksiPage> createState() => _RiwayatTransaksiPageState();
}

class _RiwayatTransaksiPageState extends State<RiwayatTransaksiPage> {
  int _currentNavIndex = 3; // Riwayat index
  final TransactionService _transactionService = TransactionService();

  @override
  void initState() {
    super.initState();
    _transactionService.initialize();
    _transactionService.transactionsNotifier.addListener(_onTransactionsChanged);
  }

  @override
  void dispose() {
    _transactionService.transactionsNotifier
        .removeListener(_onTransactionsChanged);
    super.dispose();
  }

  void _onTransactionsChanged() {
    setState(() {});
  }

  String selectedStatus = 'semua';

  List<Map<String, dynamic>> get _transactions =>
      _transactionService.transactions;

  List<Map<String, dynamic>> get filteredTransactions {
    if (selectedStatus == 'semua') return _transactions;
    return _transactions.where((t) => t['status'] == selectedStatus).toList();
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

  void _handleNavigation(int index) {
    setState(() {
      _currentNavIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/customer-home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/katalog');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/keranjang');
        break;
      case 3:
        // Already on riwayat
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
        title: const Text('Riwayat Transaksi'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Status Filter
          Padding(
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['semua', 'menunggu', 'diproses', 'selesai', 'dibatalkan']
                    .map((status) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(status),
                            selected: selectedStatus == status,
                            onSelected: (selected) {
                              setState(() {
                                selectedStatus = status;
                              });
                            },
                          ),
                        ))
                    .toList(),
              ),
            ),
          ),

          // Transaction List
          Expanded(
            child: filteredTransactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 60,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 20),
                        const Text('Tidak ada transaksi'),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/detail-transaksi',
                            arguments: {
                              'transactionId': transaction['id'],
                            },
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                Text(
                                  'ID: ${transaction['id']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(
                                            transaction['status'])
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    transaction['status'],
                                    style: TextStyle(
                                      color: _getStatusColor(
                                          transaction['status']),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              transaction['items'],
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Tanggal: ${transaction['date']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Metode: ${transaction['metode']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Pengiriman: ${transaction['alamat']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total: Rp ${transaction['total'].toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.pink,
                                  ),
                                ),
                                if (transaction['status'] == 'selesai')
                                  ElevatedButton(
                                    onPressed: transaction['reviewAdded'] == true
                                        ? null
                                        : () {
                                            Navigator.pushNamed(context, '/tambah-ulasan', arguments: {
                                              'transactionId': transaction['id'],
                                              'items': transaction['items'],
                                              'itemsArray': transaction['itemsArray'],
                                            });
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: transaction['reviewAdded'] == true
                                          ? Colors.grey
                                          : Colors.pink,
                                    ),
                                    child: Text(
                                      transaction['reviewAdded'] == true
                                          ? '✓ Ulasan Ditambahkan'
                                          : 'Tambah Ulasan',
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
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
