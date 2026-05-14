import 'package:flutter/material.dart';
import '../services/voucher_service.dart';

class LihatVoucherPage extends StatefulWidget {
  const LihatVoucherPage({super.key});

  @override
  State<LihatVoucherPage> createState() => _LihatVoucherPageState();
}

class _LihatVoucherPageState extends State<LihatVoucherPage> {
  final VoucherService _voucherService = VoucherService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voucher Tersedia'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Voucher Tersedia
            const Text(
              'Voucher Tersedia',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            // List voucher tersedia
            ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: _voucherService.vouchersNotifier,
              builder: (context, vouchers, _) {
                if (vouchers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.card_giftcard_outlined,
                          size: 60,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum ada voucher tersedia',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: vouchers.length,
                  itemBuilder: (context, index) {
                    final voucher = vouchers[index];
                    final isClaimed = _voucherService.isVoucherClaimed(index);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: isClaimed 
                              ? [Colors.grey[300]!, Colors.grey[200]!]
                              : [Colors.pink[100]!, Colors.pink[50]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Kode dan Badge
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    voucher['kode'] ?? 'N/A',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isClaimed 
                                        ? Colors.grey
                                        : Colors.pink,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      isClaimed ? 'Sudah Diklaim' : 'Tersedia',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Deskripsi
                              Text(
                                voucher['deskripsi'] ?? 'N/A',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Potongan / Benefit
                              Row(
                                children: [
                                  Icon(
                                    Icons.discount,
                                    color: Colors.pink,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    voucher['tipe'] == 'Pengiriman'
                                      ? 'Gratis Ongkir'
                                      : 'Diskon Rp ${voucher['potongan'] ?? 0}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.pink,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Syarat
                              Text(
                                'Syarat: ${voucher['syarat'] ?? 'Tanpa syarat'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Tombol Action
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: isClaimed
                                    ? null
                                    : () {
                                        _voucherService.claimVoucher(index);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Voucher ${voucher['kode']} berhasil diklaim!',
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isClaimed 
                                      ? Colors.grey
                                      : Colors.pink,
                                    disabledBackgroundColor: Colors.grey,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    isClaimed ? '✓ Sudah Diklaim' : 'Klaim Voucher',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 24),

            // Section Voucher Saya
            const Text(
              'Voucher Saya (Diklaim)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // List voucher yang sudah diklaim
            ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: _voucherService.claimedVouchersNotifier,
              builder: (context, claimedVouchers, _) {
                if (claimedVouchers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.wallet_outlined,
                          size: 60,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Anda belum mengklaim voucher apapun',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: claimedVouchers.length,
                  itemBuilder: (context, index) {
                    final voucher = claimedVouchers[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: [Colors.green[100]!, Colors.green[50]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      voucher['kode'] ?? 'N/A',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      voucher['deskripsi'] ?? 'N/A',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                onPressed: () {
                                  _voucherService.removeClaimedVoucher(index);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Voucher ${voucher['kode']} dihapus',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
