import 'package:flutter/material.dart';
import '../services/voucher_service.dart';

class EditVoucherPage extends StatefulWidget {
  final Map<String, dynamic> voucher;
  final int voucherIndex;

  const EditVoucherPage({
    super.key,
    required this.voucher,
    required this.voucherIndex,
  });

  @override
  State<EditVoucherPage> createState() => _EditVoucherPageState();
}

class _EditVoucherPageState extends State<EditVoucherPage> {
  final VoucherService _voucherService = VoucherService();
  late TextEditingController _codeCtrl;
  late TextEditingController _titleCtrl;
  late TextEditingController _discountCtrl;
  late TextEditingController _hariCtrl;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.voucher['code']);
    _titleCtrl = TextEditingController(text: widget.voucher['title']);
    _discountCtrl = TextEditingController(text: '${widget.voucher['discount']}');
    
    // Hitung hari dari expiryDate
    final expiryDate = widget.voucher['expiryDate'] as DateTime;
    final daysLeft = expiryDate.difference(DateTime.now()).inDays;
    _hariCtrl = TextEditingController(text: '$daysLeft');
    
    _isActive = widget.voucher['active'] ?? true;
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

    final updatedVoucher = {
      ...widget.voucher,
      'code': _codeCtrl.text.toUpperCase(),
      'title': _titleCtrl.text,
      'discount': int.tryParse(_discountCtrl.text) ?? 0,
      'expiryDate': DateTime.now().add(Duration(days: int.tryParse(_hariCtrl.text) ?? 30)),
      'active': _isActive,
    };

    _voucherService.updateVoucher(widget.voucherIndex, updatedVoucher);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voucher berhasil diupdate!')),
    );
    Navigator.pop(context, {
      'voucher': updatedVoucher,
      'index': widget.voucherIndex,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Voucher'),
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
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Deskripsi/Judul',
              border: OutlineInputBorder(),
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
            child: const Text('Update Voucher', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
