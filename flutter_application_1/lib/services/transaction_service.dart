import 'package:flutter/foundation.dart';

class TransactionService {
  static final TransactionService _instance = TransactionService._internal();

  factory TransactionService() {
    return _instance;
  }

  TransactionService._internal();

  final List<Map<String, dynamic>> _transactions = [
    {
      'id': 'TRX001',
      'items': 'Mawar Merah x2, Tulip Kuning x1',
      'itemsArray': [
        {'id': '1', 'nama': 'Bunga Mawar Merah', 'harga': 150000, 'quantity': 2, 'image': 'assets/images/flower1.png'},
        {'id': '2', 'nama': 'Bunga Tulip Kuning', 'harga': 120000, 'quantity': 1, 'image': 'assets/images/flower2.png'},
      ],
      'total': 250000.0,
      'status': 'selesai',
      'metode': 'Transfer Bank',
      'tanggal': DateTime.now().subtract(const Duration(days: 3)).toString().split(' ')[0],
      'alamat': 'Jl. Merdeka No. 123, Kota',
      'date': DateTime.now().subtract(const Duration(days: 3)),
      'reviewAdded': false,
    },
    {
      'id': 'TRX002',
      'items': 'Matahari x3',
      'itemsArray': [
        {'id': '3', 'nama': 'Bunga Matahari', 'harga': 100000, 'quantity': 3, 'image': 'assets/images/flower3.png'},
      ],
      'total': 180000.0,
      'status': 'selesai',
      'metode': 'E-Wallet',
      'tanggal': DateTime.now().subtract(const Duration(days: 2)).toString().split(' ')[0],
      'alamat': 'Jl. Ahmad Yani No. 45, Kota',
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'reviewAdded': false,
    },
    {
      'id': 'TRX003',
      'items': 'Sakura x1',
      'itemsArray': [
        {'id': '4', 'nama': 'Bunga Sakura', 'harga': 150000, 'quantity': 1, 'image': 'assets/images/flower4.png'},
      ],
      'total': 150000.0,
      'status': 'selesai',
      'metode': 'Kartu Kredit',
      'tanggal': DateTime.now().subtract(const Duration(days: 2)).toString().split(' ')[0],
      'alamat': 'Jl. Sudirman No. 789, Kota',
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'reviewAdded': false,
    },
    {
      'id': 'TRX004',
      'items': 'Bunga Campuran x2',
      'itemsArray': [
        {'id': '6', 'nama': 'Bunga Campuran', 'harga': 100000, 'quantity': 2, 'image': 'assets/images/flower6.png'},
      ],
      'total': 200000.0,
      'status': 'dibatalkan',
      'metode': 'Transfer Bank',
      'tanggal': DateTime.now().subtract(const Duration(days: 3)).toString().split(' ')[0],
      'alamat': 'Jl. Gatot Subroto No. 567, Kota',
      'date': DateTime.now().subtract(const Duration(days: 3)),
      'reviewAdded': false,
    },
  ];

  final ValueNotifier<List<Map<String, dynamic>>> _transactionsNotifier =
      ValueNotifier([]);

  List<Map<String, dynamic>> get transactions => _transactions;

  ValueNotifier<List<Map<String, dynamic>>> get transactionsNotifier =>
      _transactionsNotifier;

  void initialize() {
    _transactionsNotifier.value = _transactions;
  }

  // Tambah transaksi baru
  void addTransaction(Map<String, dynamic> transaction) {
    _transactions.add({
      'id': transaction['id'],
      'items': transaction['items'],
      'itemsArray': transaction['itemsArray'] ?? [], // Simpan items array juga
      'pembeli': transaction['pembeli'] ?? 'Pelanggan',
      'total': transaction['total'],
      'status': transaction['status'] ?? 'menunggu',
      'tanggal': transaction['tanggal'],
      'metode': transaction['metode'],
      'alamat': transaction['alamat'],
      'diskon': transaction['diskon'] ?? 0.0,
      'voucher': transaction['voucher'] ?? 'Tidak ada',
      'reviewAdded': false,
    });
    _transactionsNotifier.value = [..._transactions];
  }

  void updateTransactionStatus(String transactionId, String newStatus) {
    final index = _transactions.indexWhere((t) => t['id'] == transactionId);
    if (index != -1) {
      _transactions[index]['status'] = newStatus;
      _transactionsNotifier.value = [..._transactions];
    }
  }

  void updateReviewStatus(String transactionId, bool reviewed) {
    final index = _transactions.indexWhere((t) => t['id'] == transactionId);
    if (index != -1) {
      _transactions[index]['reviewAdded'] = reviewed;
      _transactionsNotifier.value = [..._transactions];
    }
  }

  void dispose() {
    _transactionsNotifier.dispose();
  }
}
