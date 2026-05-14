import 'package:flutter/material.dart';
import '../services/user_service.dart';

class AkunPembeliPage extends StatefulWidget {
  const AkunPembeliPage({super.key});

  @override
  State<AkunPembeliPage> createState() => _AkunPembeliPageState();
}

class _AkunPembeliPageState extends State<AkunPembeliPage> {
  final UserService _userService = UserService();

  void _deleteUser(String email, String nama) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus User'),
        content: Text('Hapus user "$nama"? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              _userService.deleteUser(email);
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('✓ User "$nama" berhasil dihapus')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _changeUserRole(String email, String currentRole, String nama) {
    final newRole = currentRole == 'pembeli' ? 'admin' : 'pembeli';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah Role'),
        content: Text('Ubah role "$nama" dari $currentRole menjadi $newRole?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              _userService.updateUserRole(email, newRole);
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('✓ Role "$nama" diubah menjadi $newRole')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: newRole == 'admin' ? Colors.orange : Colors.blue,
            ),
            child: Text(
              'Ubah ke $newRole',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Hanya admin dapat membuka halaman ini
    final isAdmin = _userService.userType == 'admin';

    return Scaffold(
      appBar: AppBar(title: const Text('Akun Pembeli'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isAdmin
            ? _buildPembeliList()
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Akses ditolak. Hanya admin yang dapat melihat halaman ini.',
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Kembali'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPembeliList() {
    final pembelis = _userService.getUsersByType('pembeli');

    if (pembelis.isEmpty) {
      return const Center(child: Text('Belum ada akun pembeli terdaftar.'));
    }

    return ListView.separated(
      itemCount: pembelis.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final user = pembelis[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user['nama'] ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user['email'] ?? '-',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: user['tipeUser'] == 'admin'
                          ? Colors.orange[100]
                          : Colors.blue[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      user['tipeUser'] ?? '-',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: user['tipeUser'] == 'admin'
                            ? Colors.orange[700]
                            : Colors.blue[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Tel: ${user['noTelepon'] ?? '-'}', style: const TextStyle(fontSize: 12)),
              Text('Alamat: ${user['alamat'] ?? '-'}', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _changeUserRole(
                        user['email'],
                        user['tipeUser'],
                        user['nama'],
                      ),
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Ubah Role'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _deleteUser(user['email'], user['nama']),
                      icon: const Icon(Icons.delete, size: 16),
                      label: const Text('Hapus'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      iconAlignment: IconAlignment.start,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
