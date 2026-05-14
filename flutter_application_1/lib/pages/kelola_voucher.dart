import 'package:flutter/material.dart';
import '../services/admin_api_service.dart';
import 'tambah_voucher_page.dart';
import 'edit_voucher_page.dart';

class KelolaVoucherPage extends StatefulWidget {
  const KelolaVoucherPage({super.key});

  @override
  State<KelolaVoucherPage> createState() => _KelolaVoucherPageState();
}

class _KelolaVoucherPageState extends State<KelolaVoucherPage> {
  List<Map<String, dynamic>> vouchers = [
    {
      'id': '1',
      'code': 'FLOWRIES10',
      'title': 'Diskon 10% untuk semua produk',
      'discount': 10,
      'expiryDate': DateTime.now().add(const Duration(days: 30)),
      'active': true,
    },
    {
      'id': '2',
      'code': 'BUNGA20',
      'title': 'Gratis ongkos kirim',
      'discount': 0,
      'expiryDate': DateTime.now().add(const Duration(days: 15)),
      'active': true,
    },
    {
      'id': '3',
      'code': 'PROMO25',
      'title': 'Diskon Rp 25.000 untuk pembelian minimal Rp 100.000',
      'discount': 0,
      'expiryDate': DateTime.now().add(const Duration(days: 7)),
      'active': false,
    },
  ];

  late Future<List<Map<String, dynamic>>> _vouchersFuture;
  bool _useHttpApi = false;

  @override
  void initState() {
    super.initState();
    _vouchersFuture = AdminApiService.fetchVouchers();
  }

  void _addVoucher() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TambahVoucherPage()),
    );
    if (result != null) {
      setState(() {
        vouchers.add(result);
      });
    }
  }

  void _editVoucher(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditVoucherPage(
          voucher: vouchers[index],
          voucherIndex: index,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        vouchers[result['index']] = result['voucher'];
      });
    }
  }

  void _deleteVoucher(int index) {
    debugPrint('🔴 _deleteVoucher($index) CALLED');
    final voucher = vouchers[index];
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Voucher?'),
        content: Text(
          'Yakin hapus "${voucher['code']}"?\n\n${voucher['title']}\nDiskon: ${voucher['discount']}%',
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
                // HTTP DELETE Request untuk hapus voucher dari API
                await AdminApiService.deleteVoucher(voucher['id'] ?? '$index');
                
                setState(() {
                  vouchers.removeAt(index);
                });
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✓ Voucher dihapus'),
                    backgroundColor: Colors.green,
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
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Voucher'),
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
                        _vouchersFuture = AdminApiService.fetchVouchers();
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
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addVoucher,
          ),
        ],
      ),
      body: _useHttpApi ? _buildHttpListView() : _buildLocalListView(),
    );
  }

  // Build UI dengan HTTP API
  Widget _buildHttpListView() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _vouchersFuture,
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
                      _vouchersFuture = AdminApiService.fetchVouchers();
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
            child: Text('Tidak ada voucher'),
          );
        }

        final voucherList = snapshot.data!;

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
                itemCount: voucherList.length,
                itemBuilder: (context, index) {
                  final voucher = voucherList[index];
                  final isActive = voucher['active'] as bool? ?? true;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isActive
                            ? [Colors.pink.shade300, Colors.pink.shade600]
                            : [Colors.grey.shade300, Colors.grey.shade500],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                voucher['code'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                voucher['title'],
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Berlaku sampai ${voucher['expiryDate'].toString().split(' ')[0]}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // Build UI dengan local data
  Widget _buildLocalListView() {
    return vouchers.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  size: 60,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 16),
                const Text('Tidak ada voucher'),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: vouchers.length,
            itemBuilder: (context, index) {
              final voucher = vouchers[index];
              final isActive = voucher['active'] as bool;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isActive
                        ? [Colors.pink.shade300, Colors.pink.shade600]
                        : [Colors.grey.shade300, Colors.grey.shade500],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            voucher['code'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            voucher['title'],
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Berlaku sampai ${voucher['expiryDate'].toString().split(' ')[0]}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editVoucher(index);
                        } else if (value == 'delete') {
                          _deleteVoucher(index);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
  }
}
