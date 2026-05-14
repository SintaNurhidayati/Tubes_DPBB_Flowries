import 'package:flutter/material.dart';

class CartService {
  static final CartService _instance = CartService._internal();

  factory CartService() => _instance;

  late ValueNotifier<List<Map<String, dynamic>>> _cartNotifier;

  // Cart items data - List<Map<String, dynamic>>
  final List<Map<String, dynamic>> _cartItems = [];

  CartService._internal() {
    // Initialize notifier with the cart items list
    _cartNotifier = ValueNotifier<List<Map<String, dynamic>>>(_cartItems);
  }

  // Getter for cart notifier
  ValueNotifier<List<Map<String, dynamic>>> get cartNotifier => _cartNotifier;

  // Getter for cart items
  List<Map<String, dynamic>> get cartItems => _cartItems;

  // Add item to cart or increment quantity if already exists
  void addToCart(Map<String, dynamic> product) {
    final existingIndex = _cartItems.indexWhere(
      (item) => item['id'] == product['id'],
    );

    if (existingIndex >= 0) {
      // Product already in cart, increment quantity
      _cartItems[existingIndex]['quantity'] =
          (_cartItems[existingIndex]['quantity'] ?? 1) + 1;
    } else {
      // New product, add to cart with quantity 1
      _cartItems.add({
        'id': product['id'],
        'nama': product['nama'],
        'image': product['image'],
        'harga': product['harga'],
        'quantity': 1,
        'isSelected': true,
      });
    }
    // Notify listeners
    _cartNotifier.value = [..._cartItems];
  }

  // Remove item from cart
  void removeFromCart(String productId) {
    _cartItems.removeWhere((item) => item['id'] == productId);
    _cartNotifier.value = [..._cartItems];
  }

  // Update quantity
  void updateQuantity(String productId, int quantity) {
    final index = _cartItems.indexWhere((item) => item['id'] == productId);
    if (index >= 0 && quantity > 0) {
      _cartItems[index]['quantity'] = quantity;
      _cartNotifier.value = [..._cartItems];
    }
  }

  // Toggle selection
  void toggleSelection(String productId) {
    final index = _cartItems.indexWhere((item) => item['id'] == productId);
    if (index >= 0) {
      _cartItems[index]['isSelected'] = !(_cartItems[index]['isSelected'] ?? false);
      _cartNotifier.value = [..._cartItems];
    }
  }

  // Clear cart
  void clearCart() {
    _cartItems.clear();
    _cartNotifier.value = [..._cartItems];
  }

  // Get total price of selected items
  int getTotalPrice() {
    int total = 0;
    for (var item in _cartItems) {
      if (item['isSelected'] == true) {
        total += ((item['harga'] ?? 0) * (item['quantity'] ?? 1)) as int;
      }
    }
    return total;
  }

  // Get cart item count
  int getCartCount() {
    return _cartItems.length;
  }
}
