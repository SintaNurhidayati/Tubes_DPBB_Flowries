import 'dart:convert';
import 'package:http/http.dart' as http;

/// AdminApiService untuk handle HTTP requests admin operations
/// Implementasi 3 HTTP Methods: GET, POST, PUT, DELETE
class AdminApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // ==================== PRODUK OPERATIONS ====================

  /// HTTP GET REQUEST - Fetch daftar produk dari API
  static Future<List<Map<String, dynamic>>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts?_limit=10'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        // Convert API response ke format produk lokal
        return data
            .asMap()
            .entries
            .map((entry) => {
                  'id': '${entry.key + 1}',
                  'nama': entry.value['title'] ?? 'Produk Tanpa Nama',
                  'deskripsi': entry.value['body'] ?? '',
                  'harga': ((entry.key + 1) * 50000).toInt(),
                  'stok': ((entry.key + 1) * 5).toInt(),
                  'rating': 4.5,
                  'jumlahUlasan': 0,
                  'image': 'assets/images/flower1.png',
                  'apiId': entry.value['id'],
                })
            .toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  /// HTTP POST REQUEST - Tambah produk baru ke API
  static Future<Map<String, dynamic>> addProduct({
    required String nama,
    required String deskripsi,
    required int harga,
    required int stok,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'title': nama,
          'body': deskripsi,
          'userId': 1,
        }),
      );

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        return {
          'id': '${data['id']}',
          'nama': nama,
          'deskripsi': deskripsi,
          'harga': harga,
          'stok': stok,
          'rating': 4.5,
          'jumlahUlasan': 0,
          'image': 'assets/images/flower1.png',
          'apiId': data['id'],
        };
      } else {
        throw Exception('Failed to add product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding product: $e');
    }
  }

  /// HTTP PUT REQUEST - Edit/update produk di API
  static Future<Map<String, dynamic>> updateProduct({
    required String productId,
    required String nama,
    required String deskripsi,
    required int harga,
    required int stok,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/posts/$productId'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'id': productId,
          'title': nama,
          'body': deskripsi,
          'userId': 1,
        }),
      );

      if (response.statusCode == 200) {
        return {
          'id': productId,
          'nama': nama,
          'deskripsi': deskripsi,
          'harga': harga,
          'stok': stok,
          'rating': 4.5,
          'jumlahUlasan': 0,
          'image': 'assets/images/flower1.png',
          'apiId': int.parse(productId),
        };
      } else {
        throw Exception('Failed to update product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating product: $e');
    }
  }

  /// HTTP DELETE REQUEST - Hapus produk dari API
  static Future<void> deleteProduct(String productId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/posts/$productId'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting product: $e');
    }
  }

  // ==================== VOUCHER OPERATIONS ====================

  /// HTTP GET REQUEST - Fetch daftar voucher dari API
  static Future<List<Map<String, dynamic>>> fetchVouchers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/comments?_limit=5'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data
            .asMap()
            .entries
            .map((entry) => {
                  'id': '${entry.key + 1}',
                  'code': 'VOUCHER${entry.key + 1}',
                  'title': (entry.value['name'] as String).substring(0, 20),
                  'discount': ((entry.key + 1) * 5),
                  'expiryDate': DateTime.now().add(Duration(days: (entry.key + 1) * 10)),
                  'active': entry.key % 2 == 0,
                  'apiId': entry.value['id'],
                })
            .toList();
      } else {
        throw Exception('Failed to load vouchers: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching vouchers: $e');
    }
  }

  /// HTTP POST REQUEST - Tambah voucher baru ke API
  static Future<Map<String, dynamic>> addVoucher({
    required String code,
    required String title,
    required int discount,
    required int expiryDays,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/comments'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': code,
          'email': title,
          'body': 'Diskon: $discount%',
        }),
      );

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        return {
          'id': '${data['id']}',
          'code': code,
          'title': title,
          'discount': discount,
          'expiryDate': DateTime.now().add(Duration(days: expiryDays)),
          'active': true,
          'apiId': data['id'],
        };
      } else {
        throw Exception('Failed to add voucher: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding voucher: $e');
    }
  }

  /// HTTP PUT REQUEST - Edit/update voucher di API
  static Future<Map<String, dynamic>> updateVoucher({
    required String voucherId,
    required String code,
    required String title,
    required int discount,
    required int expiryDays,
    required bool active,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/comments/$voucherId'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'id': voucherId,
          'name': code,
          'email': title,
          'body': 'Diskon: $discount%',
        }),
      );

      if (response.statusCode == 200) {
        return {
          'id': voucherId,
          'code': code,
          'title': title,
          'discount': discount,
          'expiryDate': DateTime.now().add(Duration(days: expiryDays)),
          'active': active,
          'apiId': int.parse(voucherId),
        };
      } else {
        throw Exception('Failed to update voucher: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating voucher: $e');
    }
  }

  /// HTTP DELETE REQUEST - Hapus voucher dari API
  static Future<void> deleteVoucher(String voucherId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/comments/$voucherId'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete voucher: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting voucher: $e');
    }
  }

  // ==================== TRANSAKSI OPERATIONS ====================

  /// HTTP GET REQUEST - Fetch daftar transaksi dari API
  static Future<List<Map<String, dynamic>>> fetchTransactions() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users?_limit=5'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        final statuses = ['menunggu', 'diproses', 'selesai', 'dibatalkan'];
        return data
            .asMap()
            .entries
            .map((entry) => {
                  'id': 'TRX${String.fromCharCodes(List.generate(5, (i) => 65 + i))}_${entry.key + 1}',
                  'items': '${(entry.key + 1) * 2} item(s)',
                  'pembeli': entry.value['name'] ?? 'Pembeli',
                  'total': ((entry.key + 1) * 100000).toDouble(),
                  'status': statuses[entry.key % statuses.length],
                  'tanggal': DateTime.now().subtract(Duration(days: entry.key + 1)).toString().split(' ')[0],
                  'apiId': entry.value['id'],
                })
            .toList();
      } else {
        throw Exception('Failed to load transactions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching transactions: $e');
    }
  }

  /// HTTP PUT REQUEST - Update status transaksi di API
  static Future<Map<String, dynamic>> updateTransactionStatus({
    required String transactionId,
    required String newStatus,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/${transactionId.hashCode % 10 + 1}'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'status': newStatus,
        }),
      );

      if (response.statusCode == 200) {
        return {
          'id': transactionId,
          'status': newStatus,
          'updated': true,
        };
      } else {
        throw Exception('Failed to update status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating status: $e');
    }
  }

  /// HTTP DELETE REQUEST - Batalkan/hapus transaksi dari API
  static Future<void> cancelTransaction(String transactionId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/users/${transactionId.hashCode % 10 + 1}'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to cancel transaction: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error canceling transaction: $e');
    }
  }
}
