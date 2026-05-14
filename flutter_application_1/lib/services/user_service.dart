import 'package:flutter/material.dart';

class UserService {
  static final UserService _instance = UserService._internal();

  factory UserService() {
    return _instance;
  }

  UserService._internal();

  Map<String, dynamic> _currentUser = {};
  final ValueNotifier<Map<String, dynamic>> userNotifier = ValueNotifier({});

  // In-memory user store for demo purposes
  final List<Map<String, dynamic>> _users = [
    {
      'nama': 'Admin',
      'email': 'admin@gmail.com',
      'tipeUser': 'admin',
      'noTelepon': '081234567890',
      'alamat': 'Jl. Admin No. 1',
    },
    {
      'nama': 'Budi Santoso',
      'email': 'budi@gmail.com',
      'tipeUser': 'pembeli',
      'noTelepon': '081234567891',
      'alamat': 'Jl. Merdeka No. 123, Kota',
    },
    {
      'nama': 'Siti Rahmawati',
      'email': 'siti@gmail.com',
      'tipeUser': 'pembeli',
      'noTelepon': '081234567892',
      'alamat': 'Jl. Ahmad Yani No. 45, Kota',
    },
    {
      'nama': 'Rina Kusuma',
      'email': 'rina@gmail.com',
      'tipeUser': 'pembeli',
      'noTelepon': '081234567893',
      'alamat': 'Jl. Sudirman No. 789, Kota',
    },
    {
      'nama': 'Dewi Lestari',
      'email': 'dewi@gmail.com',
      'tipeUser': 'pembeli',
      'noTelepon': '081234567894',
      'alamat': 'Jl. Gatot Subroto No. 567, Kota',
    },
  ];

  List<Map<String, dynamic>> get users => List.unmodifiable(_users);

  void addUser(Map<String, dynamic> userData) {
    _users.add(userData);
    debugPrint('➕ User registered: ${userData['email']}');
  }

  List<Map<String, dynamic>> getUsersByType(String tipe) {
    return _users.where((u) => u['tipeUser'] == tipe).toList();
  }

  // Hapus user berdasarkan email
  bool deleteUser(String email) {
    final index = _users.indexWhere((u) => u['email'] == email);
    if (index != -1) {
      final userName = _users[index]['nama'] ?? email;
      _users.removeAt(index);
      debugPrint('🗑️ User dihapus: $userName');
      return true;
    }
    return false;
  }

  // Update role user
  bool updateUserRole(String email, String newRole) {
    final index = _users.indexWhere((u) => u['email'] == email);
    if (index != -1) {
      final userName = _users[index]['nama'] ?? email;
      _users[index]['tipeUser'] = newRole;
      debugPrint('✏️ Role diubah: $userName → $newRole');
      return true;
    }
    return false;
  }

  Map<String, dynamic> get currentUser => _currentUser;

  void setCurrentUser(Map<String, dynamic> userData) {
    _currentUser = userData;
    userNotifier.value = userData;
    debugPrint('✅ User logged in: ${userData['nama']} (${userData['email']})');
  }

  void clearCurrentUser() {
    _currentUser = {};
    userNotifier.value = {};
    debugPrint('✅ User logged out');
  }

  bool get isLoggedIn =>
      _currentUser.isNotEmpty && _currentUser.containsKey('email');

  String get userName => _currentUser['nama'] ?? 'User';
  String get userEmail => _currentUser['email'] ?? '';
  String get userType => _currentUser['tipeUser'] ?? 'pembeli';
}
