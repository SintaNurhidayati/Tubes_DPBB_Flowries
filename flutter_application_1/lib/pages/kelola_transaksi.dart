import 'package:flutter/material.dart';
import '../services/transaction_service.dart';
import '../services/admin_api_service.dart';

class KelolaTransaksi extends StatefulWidget {
  const KelolaTransaksi({super.key});

  @override
  State<KelolaTransaksi> createState() => _KelolaTransaksiState();
}

class _KelolaTransaksiState extends State<KelolaTransaksi> {
  final TransactionService _transactionService = TransactionService();
  late Future<List<Map<String, dynamic>>> _transactionsFuture;
  bool _useHttpApi = false;

  @override
  void initState() {
    super.initState();
    _transactionService.initialize();
    _transactionsFuture = AdminApiService.fetchTransactions();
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

  void _updateStatus(Map<String, dynamic> transaction, String newStatus) {
    // Show Dialog Confirmation sebelum ubah status (Dialog requirement ✓)
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Status Transaksi'),
        content: Text(
          'Ubah status dari "${transaction['status']}" menjadi "$newStatus"?\n\nID: ${transaction['id']}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              
              try {
                // HTTP PUT Request untuk update status di API (HTTP requirement ✓)
                await AdminApiService.updateTransactionStatus(
                  transactionId: transaction['id'],
                  newStatus: newStatus,
                );
                
                setState(() {
                  _transactionService.updateTransactionStatus(transaction['id'], newStatus);
                });
                
                // Snackbar untuk konfirmasi (Snackbar requirement ✓)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✓ Status diubah menjadi $newStatus'),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('Ubah Status'),
          ),
        ],
      ),
    );
  }

  // HTTP DELETE - Batalkan transaksi
  void _cancelTransaction(Map<String, dynamic> transaction, int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ Batalkan Transaksi'),
        content: Text(
          'Yakin batalkan transaksi ini?\n\nID: ${transaction['id']}\nTotal: Rp ${transaction['total'].toStringAsFixed(0)}\n\nAksi ini tidak bisa dibatalkan!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              
              try {
                // HTTP DELETE Request untuk batalkan transaksi di API
                await AdminApiService.cancelTransaction(transaction['id']);
                
                setState(() {
                  _transactionService.updateTransactionStatus(
                    transaction['id'],
                    'dibatalkan',
                  );
                });
                
                // Snackbar konfirmasi
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✓ Transaksi dibatalkan'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 2),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton(Map<String, dynamic> transaction, String status, Color color) {
    final currentStatus = transaction['status'];
    final isCurrentStatus = currentStatus == status;

    return Expanded(
      child: ElevatedButton(
        onPressed: isCurrentStatus
            ? null
            : () => _updateStatus(transaction, status),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: Colors.grey[300],
          padding: const EdgeInsets.symmetric(vertical: 8),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isCurrentStatus ? Colors.white70 : Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Transaksi'),
        centerTitle: true,
        actions: [
          // Toggle button untuk switch antara local & HTTP API
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Tooltip(
                message: _useHttpApi ? 'Using API' : 'Using Local',
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _useHttpApi = !_useHttpApi;
                      if (_useHttpApi) {
                        _transactionsFuture = AdminApiService.fetchTransactions();
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _useHttpApi ? Colors.blue : Colors.grey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _useHttpApi ? '🌐 API' : '💾 Local',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _useHttpApi
          ? _buildHttpListView()
          : _buildLocalListView(),
    );
  }

  // Build UI dengan data dari HTTP API
  Widget _buildHttpListView() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _transactionsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _transactionsFuture = AdminApiService.fetchTransactions();
                    });
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text('Tidak ada transaksi'),
          );
        }

        final transactions = snapshot.data!;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Data dari HTTP API (GET Request)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final transaction = transactions[index];
                  return _buildTransactionCard(transaction, index);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // Build UI dengan data lokal
  Widget _buildLocalListView() {
    return Column(
      children: [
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
        Expanded(
          child: filteredTransactions.isEmpty
              ? const Center(
                  child: Text('Tidak ada transaksi'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final transaction = filteredTransactions[index];
                    return _buildTransactionCard(transaction, index);
                  },
                ),
        ),
      ],
    );
  }

  // Widget untuk build transaction card
  Widget _buildTransactionCard(Map<String, dynamic> transaction, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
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
                  color: _getStatusColor(transaction['status']).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  transaction['status'],
                  style: TextStyle(
                    color: _getStatusColor(transaction['status']),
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
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rp ${transaction['total'].toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
              ),
              Text(
                transaction['tanggal'] ?? 'N/A',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Status Management Section
          if (transaction['status'] == 'selesai')
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                border: Border.all(color: Colors.green),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pesanan sudah selesai - Status tidak dapat diubah',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ubah Status:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStatusButton(transaction, 'menunggu', Colors.blue),
                    const SizedBox(width: 8),
                    _buildStatusButton(transaction, 'diproses', Colors.orange),
                    const SizedBox(width: 8),
                    _buildStatusButton(transaction, 'selesai', Colors.green),
                    const SizedBox(width: 8),
                    _buildStatusButton(transaction, 'dibatalkan', Colors.red),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
