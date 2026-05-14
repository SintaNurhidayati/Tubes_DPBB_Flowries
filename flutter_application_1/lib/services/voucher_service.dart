import 'package:flutter/foundation.dart';

class VoucherService {
  static final VoucherService _instance = VoucherService._internal();

  factory VoucherService() => _instance;

  late ValueNotifier<List<Map<String, dynamic>>> _vouchersNotifier;
  late ValueNotifier<List<Map<String, dynamic>>> _claimedVouchersNotifier;

  // Vouchers data - List<Map<String, dynamic>>
  final List<Map<String, dynamic>> _vouchers = [
    {
      'id': '1',
      'kode': 'BUNGA2024',
      'potongan': 20000,
      'syarat': 'Minimal pembelian Rp 100.000',
      'deskripsi': 'Diskon untuk pembelian bunga',
      'tipe': 'Nominal',
      'expired': false,
    },
    {
      'id': '2',
      'kode': 'HEMAT50',
      'potongan': 50000,
      'syarat': 'Minimal pembelian Rp 250.000',
      'deskripsi': 'Diskon besar untuk pembelian banyak',
      'tipe': 'Nominal',
      'expired': false,
    },
    {
      'id': '3',
      'kode': 'GRATIS_ONGKIR',
      'potongan': 0,
      'syarat': 'Bebas ongkos kirim untuk semua pembelian',
      'deskripsi': 'Gratis ongkos kirim',
      'tipe': 'Pengiriman',
      'expired': false,
    },
  ];

  // Claimed vouchers - customer telah mengklaim voucher ini
  final List<Map<String, dynamic>> _claimedVouchers = [];

  VoucherService._internal() {
    // Initialize notifiers
    _vouchersNotifier = ValueNotifier<List<Map<String, dynamic>>>(_vouchers);
    _claimedVouchersNotifier = ValueNotifier<List<Map<String, dynamic>>>(_claimedVouchers);
  }

  // Getter for vouchers notifier
  ValueNotifier<List<Map<String, dynamic>>> get vouchersNotifier => _vouchersNotifier;

  // Getter for claimed vouchers notifier
  ValueNotifier<List<Map<String, dynamic>>> get claimedVouchersNotifier => _claimedVouchersNotifier;

  // Getter for vouchers
  List<Map<String, dynamic>> get vouchers => _vouchers;

  // Getter for claimed vouchers
  List<Map<String, dynamic>> get claimedVouchers => _claimedVouchers;

  // Add new voucher
  void addVoucher(Map<String, dynamic> voucher) {
    // Generate new ID
    final newId = (_vouchers.isEmpty ? 0 : int.parse(_vouchers.last['id'])) + 1;
    final newVoucher = {
      ...voucher,
      'id': newId.toString(),
    };
    _vouchers.add(newVoucher);
    // Notify listeners
    _vouchersNotifier.value = [..._vouchers];
  }

  // Update voucher
  void updateVoucher(int index, Map<String, dynamic> voucher) {
    if (index >= 0 && index < _vouchers.length) {
      _vouchers[index] = {
        ...voucher,
        'id': _vouchers[index]['id'], // Keep original ID
      };
      // Notify listeners
      _vouchersNotifier.value = [..._vouchers];
    }
  }

  // Delete voucher
  void deleteVoucher(int index) {
    if (index >= 0 && index < _vouchers.length) {
      _vouchers.removeAt(index);
      // Notify listeners
      _vouchersNotifier.value = [..._vouchers];
    }
  }

  // Get vouchers count
  int getVoucherCount() {
    return _vouchers.length;
  }

  // Claim voucher - customer mengklaim voucher
  void claimVoucher(int voucherIndex) {
    if (voucherIndex >= 0 && voucherIndex < _vouchers.length) {
      final voucher = _vouchers[voucherIndex];
      
      // Check if already claimed
      final alreadyClaimed = _claimedVouchers.any((v) => v['id'] == voucher['id']);
      if (alreadyClaimed) {
        debugPrint('⚠️ Voucher ${voucher['kode']} sudah diklaim');
        return;
      }

      // Add to claimed vouchers
      _claimedVouchers.add({
        ...voucher,
        'claimedAt': DateTime.now().toIso8601String(),
        'used': false, // Belum digunakan dalam transaksi
      });
      
      _claimedVouchersNotifier.value = [..._claimedVouchers];
      debugPrint('✅ Voucher ${voucher['kode']} diklaim');
    }
  }

  // Remove claimed voucher - customer menghapus voucher dari list klaim
  void removeClaimedVoucher(int claimIndex) {
    if (claimIndex >= 0 && claimIndex < _claimedVouchers.length) {
      final voucher = _claimedVouchers[claimIndex];
      _claimedVouchers.removeAt(claimIndex);
      _claimedVouchersNotifier.value = [..._claimedVouchers];
      debugPrint('✅ Voucher ${voucher['kode']} dihapus dari klaim');
    }
  }

  // Check if voucher already claimed
  bool isVoucherClaimed(int voucherIndex) {
    if (voucherIndex >= 0 && voucherIndex < _vouchers.length) {
      final voucherId = _vouchers[voucherIndex]['id'];
      return _claimedVouchers.any((v) => v['id'] == voucherId);
    }
    return false;
  }

  // Get claimed voucher by code (untuk dipakai di payment)
  Map<String, dynamic>? getClaimedVoucherByCode(String kode) {
    try {
      return _claimedVouchers.firstWhere((v) => v['kode'] == kode);
    } catch (e) {
      return null;
    }
  }
}
