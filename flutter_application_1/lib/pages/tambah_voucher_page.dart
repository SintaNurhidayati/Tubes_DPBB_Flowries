import 'package:flutter/material.dart';
import '../services/voucher_service.dart';

class TambahVoucherPage extends StatefulWidget {
  const TambahVoucherPage({super.key});

  @override
  State<TambahVoucherPage> createState() => _TambahVoucherPageState();
}

class _TambahVoucherPageState extends State<TambahVoucherPage> {
  final VoucherService _voucherService = VoucherService();
  late TextEditingController _codeCtrl;
  late TextEditingController _titleCtrl;
  late TextEditingController _discountCtrl;
  late TextEditingController _hariCtrl;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController();
    _titleCtrl = TextEditingController();
    _discountCtrl = TextEditingController();
    _hariCtrl = TextEditingController(text: '30');
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _discountCtrl.dispose();
    _hariCtrl.dispose();
    super.dispose();
  }

  void _saveVoucher() {
    if (_codeCtrl.text.isEmpty || _titleCtrl.text.isEmpty || _discountCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi!')),
      );
      return;
    }

    final newVoucher = {
      'id': '${_voucherService.vouchers.length + 1}',
      'code': _codeCtrl.text.toUpperCase(),
      'title': _titleCtrl.text,
      'discount': int.tryParse(_discountCtrl.text) ?? 0,
      'expiryDate': DateTime.now().add(Duration(days: int.tryParse(_hariCtrl.text) ?? 30)),
      'active': _isActive,
    };

    _voucherService.addVoucher(newVoucher);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voucher berhasil ditambahkan!')),
    );
    Navigator.pop(context, newVoucher);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Voucher'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _codeCtrl,
            decoration: const InputDecoration(
              labelText: 'Kode Voucher',
              border: OutlineInputBorder(),
              hintText: 'CONTOH2024',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Deskripsi/Judul',
              border: OutlineInputBorder(),
              hintText: 'Diskon 10% untuk semua produk',
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _discountCtrl,
            decoration: const InputDecoration(
              labelText: 'Diskon (%)',
              border: OutlineInputBorder(),
              suffixText: '%',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _hariCtrl,
            decoration: const InputDecoration(
              labelText: 'Berlaku (hari)',
              border: OutlineInputBorder(),
              suffixText: 'hari',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: const Text('Aktif:'),
              ),
              Switch(
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saveVoucher,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: const Color(0xFFFFCDE6),
              foregroundColor: Colors.black,
            ),
            child: const Text('Simpan Voucher', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
