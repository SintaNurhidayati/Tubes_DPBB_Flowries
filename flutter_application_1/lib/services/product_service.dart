import 'package:flutter/foundation.dart';

class ProductService {
  static final ProductService _instance = ProductService._internal();

  factory ProductService() => _instance;

  late ValueNotifier<List<Map<String, dynamic>>> _productsNotifier;

  // Products data - List<Map<String, dynamic>>
  final List<Map<String, dynamic>> _products = [
    {
      'id': '1',
      'nama': 'Bunga Mawar Merah',
      'deskripsi': 'Bunga mawar merah segar berkualitas premium',
      'harga': 150000,
      'stok': 25,
      'rating': 4.8,
      'jumlahUlasan': 234,
      'image': 'assets/images/flower1.png'
    },
    {
      'id': '2',
      'nama': 'Bunga Tulip Kuning',
      'deskripsi': 'Tulip kuning asli Belanda',
      'harga': 120000,
      'stok': 30,
      'rating': 4.6,
      'jumlahUlasan': 156,
      'image': 'assets/images/flower2.png'
    },
    {
      'id': '3',
      'nama': 'Bunga Matahari',
      'deskripsi': 'Matahari cerah yang indah',
      'harga': 100000,
      'stok': 40,
      'rating': 4.7,
      'jumlahUlasan': 189,
      'image': 'assets/images/flower3.png'
    },
    {
      'id': '4',
      'nama': 'Bunga Sakura',
      'deskripsi': 'Sakura cantik yang melambangkan keindahan',
      'harga': 130000,
      'stok': 20,
      'rating': 4.9,
      'jumlahUlasan': 267,
      'image': 'assets/images/flower4.png'
    },
    {
      'id': '5',
      'nama': 'Bunga Anggrek Putih',
      'deskripsi': 'Anggrek putih elegan tahan lama',
      'harga': 175000,
      'stok': 15,
      'rating': 4.5,
      'jumlahUlasan': 98,
      'image': 'assets/images/flower5.png'
    },
    {
      'id': '6',
      'nama': 'Bunga Bouquet Campur',
      'deskripsi': 'Rangkaian bunga warna-warni',
      'harga': 200000,
      'stok': 12,
      'rating': 4.9,
      'jumlahUlasan': 315,
      'image': 'assets/images/flower6.png'
    },
  ];

  ProductService._internal() {
    // Initialize notifier with the products list
    _productsNotifier = ValueNotifier<List<Map<String, dynamic>>>(_products);
  }

  // Getter for products notifier
  ValueNotifier<List<Map<String, dynamic>>> get productsNotifier => _productsNotifier;

  // Getter for products
  List<Map<String, dynamic>> get products => _products;

  // Add new product
  void addProduct(Map<String, dynamic> product) {
    // Generate new ID
    final newId = (int.parse(_products.last['id']) + 1).toString();
    final newProduct = {
      ...product,
      'id': newId,
    };
    _products.add(newProduct);
    // Notify listeners
    _productsNotifier.value = [..._products];
  }

  // Update product
  void updateProduct(int index, Map<String, dynamic> product) {
    if (index >= 0 && index < _products.length) {
      _products[index] = {
        ...product,
        'id': _products[index]['id'], // Keep original ID
      };
      // Notify listeners
      _productsNotifier.value = [..._products];
    }
  }

  // Delete product
  void deleteProduct(int index) {
    if (index >= 0 && index < _products.length) {
      _products.removeAt(index);
      // Notify listeners
      _productsNotifier.value = [..._products];
    }
  }

  // Get products count
  int getProductCount() {
    return _products.length;
  }
}
