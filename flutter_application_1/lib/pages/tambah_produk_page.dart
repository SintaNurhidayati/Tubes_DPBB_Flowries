import 'package:flutter/material.dart';
import '../services/product_service.dart';

class TambahProdukPage extends StatefulWidget {
  const TambahProdukPage({super.key});

  @override
  State<TambahProdukPage> createState() => _TambahProdukPageState();
}

class _TambahProdukPageState extends State<TambahProdukPage> {
  final ProductService _productService = ProductService();
  late TextEditingController _namaCtrl;
  late TextEditingController _deskripsiCtrl;
  late TextEditingController _hargaCtrl;
  late TextEditingController _stokCtrl;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController();
    _deskripsiCtrl = TextEditingController();
    _hargaCtrl = TextEditingController();
    _stokCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _deskripsiCtrl.dispose();
    _hargaCtrl.dispose();
    _stokCtrl.dispose();
    super.dispose();
  }

  void _saveProduk() {
    if (_namaCtrl.text.isEmpty || _hargaCtrl.text.isEmpty || _stokCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi!')),
      );
      return;
    }

    final newProduct = {
      'id': '${_productService.products.length + 1}',
      'nama': _namaCtrl.text,
      'deskripsi': _deskripsiCtrl.text,
      'harga': int.tryParse(_hargaCtrl.text) ?? 0,
      'stok': int.tryParse(_stokCtrl.text) ?? 0,
      'rating': 4.5,
      'jumlahUlasan': 0,
      'image': 'assets/images/flower1.png',
    };

    _productService.addProduct(newProduct);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produk berhasil ditambahkan!')),
    );
    Navigator.pop(context, newProduct);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Produk'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _namaCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Produk',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _deskripsiCtrl,
            decoration: const InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _hargaCtrl,
            decoration: const InputDecoration(
              labelText: 'Harga',
              border: OutlineInputBorder(),
              prefixText: 'Rp ',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _stokCtrl,
            decoration: const InputDecoration(
              labelText: 'Stok',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saveProduk,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: const Color(0xFFFFCDE6),
              foregroundColor: Colors.black,
            ),
            child: const Text('Simpan Produk', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
