import 'package:flutter/material.dart';
import '../services/voucher_service.dart';
import '../services/transaction_service.dart';
import '../services/cart_service.dart';

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key});

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  final VoucherService _voucherService = VoucherService();
  final TransactionService _transactionService = TransactionService();
  final CartService _cartService = CartService();

  late List<Map<String, dynamic>> _cartItems;
  double _totalFromArgs = 0.0;
  bool _initialized = false;

  final List<String> _paymentMethods = [
    'Transfer Bank',
    'E-Wallet',
    'Kartu Kredit',
    'COD'
  ];

  String? selectedVoucher;
  String? selectedPaymentMethod;
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cartItems = [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initializeCart();
      _initialized = true;
    }
  }

  void _initializeCart() {
    // Get arguments from navigation
    final args = ModalRoute.of(context)?.settings.arguments;
    
    if (args is Map<String, dynamic>) {
      // Dari keranjang atau detail produk dengan arguments
      if (args.containsKey('items') && args['items'] != null) {
        // Dari keranjang
        _cartItems = List<Map<String, dynamic>>.from(args['items'] as List);
        _totalFromArgs = (args['total'] as num?)?.toDouble() ?? 0.0;
      } else if (args.containsKey('name') || args.containsKey('nama')) {
        // Dari detail produk (single item)
        final nama = args['name'] ?? args['nama'] ?? 'Produk';
        final harga = args['price'] ?? args['harga'];
        
        _cartItems = [
          {
            'id': args['id'] ?? '',
            'nama': nama,
            'harga': harga is num ? harga : 0.0,
            'quantity': 1,
            'image': args['image'] ?? 'assets/images/flower1.png',
          }
        ];
      }
    }
    
    // Jika _cartItems masih kosong, gunakan cart service
    if (_cartItems.isEmpty) {
      _cartItems = _cartService.cartItems;
    }
  }

  double get _subtotal {
    return _cartItems.fold(
      0.0,
      (sum, item) => sum + ((item['harga'] ?? item['price'] ?? 0) * (item['quantity'] ?? 1)),
    );
  }

  double get _shippingCost {
    // Cek apakah voucher yang dipilih termasuk gratis ongkir
    if (selectedVoucher != null) {
      final voucher = _voucherService.getClaimedVoucherByCode(selectedVoucher!);
      if (voucher != null && voucher['tipe'] == 'Pengiriman') {
        return 0.0;
      }
    }
    return 25000.0;
  }

  double get _discount {
    if (selectedVoucher != null) {
      final voucher = _voucherService.getClaimedVoucherByCode(selectedVoucher!);
      if (voucher != null && voucher['tipe'] == 'Nominal') {
        return voucher['potongan'].toDouble();
      }
    }
    return 0.0;
  }

  double get _total {
    return _subtotal - _discount + _shippingCost;
  }

  void _processPayment() {
    if (selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih metode pembayaran')),
      );
      return;
    }

    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat pengiriman harus diisi')),
      );
      return;
    }

    // Generate ID Transaksi
    final transactionId = 'TRX${DateTime.now().millisecondsSinceEpoch}';
    
    // Hitung items string untuk display
    final itemsString = _cartItems
        .map((item) => '${item['quantity'] ?? 1}x ${item['nama'] ?? item['name'] ?? 'Produk'}')
        .join(', ');

    // Simpan transaksi ke TransactionService dengan items array juga
    _transactionService.addTransaction({
      'id': transactionId,
      'items': itemsString,
      'itemsArray': _cartItems, // Simpan juga array lengkap untuk ulasan
      'pembeli': 'Pelanggan', // Bisa diubah dengan data user aktual
      'total': _total,
      'status': 'menunggu', // Status awal pembayaran
      'tanggal': DateTime.now().toString().split(' ')[0],
      'metode': selectedPaymentMethod,
      'alamat': _addressController.text,
      'diskon': _discount,
      'voucher': selectedVoucher ?? 'Tidak ada',
    });

    // Clear cart setelah pembayaran
    _cartService.clearCart();

    // Tampilkan dialog sukses
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('✓ Pembayaran Berhasil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID Transaksi: $transactionId'),
            const SizedBox(height: 10),
            Text('Total: Rp ${_total.toStringAsFixed(0)}'),
            const SizedBox(height: 10),
            Text('Metode: $selectedPaymentMethod'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: const Text(
                'Transaksi Anda akan disimpan di Riwayat Transaksi',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigasi ke halaman riwayat transaksi
              Navigator.pushReplacementNamed(context, '/riwayat');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
            ),
            child: const Text(
              'Lihat Riwayat Transaksi',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cart Items Section
            const Text(
              'Ringkasan Pesanan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: _cartItems
                    .map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(item['nama'] ?? item['name'] ?? 'Produk'),
                              ),
                              Text(
                                '${item['quantity'] ?? 1}x Rp ${(item['harga'] ?? item['price'] ?? 0).toStringAsFixed(0)}',
                                textAlign: TextAlign.right,
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),

            // Voucher Section
            const Text(
              'Voucher Saya',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: _voucherService.claimedVouchersNotifier,
              builder: (context, claimedVouchers, _) {
                if (claimedVouchers.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.card_giftcard_outlined,
                          size: 40,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Anda belum mengklaim voucher apapun',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/lihat-voucher');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pink,
                          ),
                          child: const Text(
                            'Klaim Voucher Sekarang',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    ...claimedVouchers.map((voucher) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: selectedVoucher == voucher['kode']
                                  ? Colors.pink
                                  : Colors.grey[300]!,
                              width: selectedVoucher == voucher['kode'] ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: RadioListTile(
                            title: Text(
                              voucher['kode'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(voucher['deskripsi'] ?? 'N/A'),
                            value: voucher['kode'],
                            groupValue: selectedVoucher,
                            onChanged: (value) {
                              setState(() {
                                selectedVoucher = value;
                              });
                            },
                          ),
                        )),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue[600],
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pilih voucher di atas atau klaim voucher baru',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Shipping Address
            const Text(
              'Alamat Pengiriman',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Masukkan alamat lengkap',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Payment Method
            const Text(
              'Metode Pembayaran',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ..._paymentMethods.map((method) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: RadioListTile(
                    title: Text(method),
                    value: method,
                    groupValue: selectedPaymentMethod,
                    onChanged: (value) {
                      setState(() {
                        selectedPaymentMethod = value;
                      });
                    },
                  ),
                )),
            const SizedBox(height: 20),

            // Price Summary
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal:'),
                      Text('Rp ${_subtotal.toStringAsFixed(0)}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ongkos Kirim:'),
                      Text('Rp ${_shippingCost.toStringAsFixed(0)}'),
                    ],
                  ),
                  if (_discount > 0)
                    Column(
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Diskon:'),
                            Text('-Rp ${_discount.toStringAsFixed(0)}'),
                          ],
                        ),
                      ],
                    ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Rp ${_total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.pink,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Checkout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Lakukan Pembayaran',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }
}
