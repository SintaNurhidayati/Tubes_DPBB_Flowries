import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/admin_api_service.dart';
import 'tambah_produk_page.dart';
import 'edit_produk_page.dart';

class KelolaProduk extends StatefulWidget {
  const KelolaProduk({super.key});

  @override
  State<KelolaProduk> createState() => _KelolaProdukState();
}

class _KelolaProdukState extends State<KelolaProduk> {
  final ProductService _productService = ProductService();
  late Future<List<Map<String, dynamic>>> _productsFuture;
  bool _useHttpApi = false;

  @override
  void initState() {
    super.initState();
    _productService.productsNotifier.addListener(_onProductsChanged);
    _productsFuture = AdminApiService.fetchProducts();
  }

  @override
  void dispose() {
    _productService.productsNotifier.removeListener(_onProductsChanged);
    super.dispose();
  }

  void _onProductsChanged() {
    setState(() {});
  }

  List<Map<String, dynamic>> get products => _productService.products;

  void addProduct() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TambahProdukPage()),
    );
    if (result != null) {
      setState(() {});
    }
  }

  void editProduct(int idx) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProdukPage(
          product: products[idx],
          productIndex: idx,
        ),
      ),
    );
    if (result != null) {
      setState(() {});
    }
  }

  void deleteProduct(int idx) {
    debugPrint('🔴 deleteProduct($idx) CALLED');
    final product = products[idx];
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk?'),
        content: Text('Yakin hapus "${product['nama']}"?\n\nHarga: Rp ${product['harga']}\nStok: ${product['stok']}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tidak')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              
              try {
                // HTTP DELETE Request untuk hapus dari API
                await AdminApiService.deleteProduct(product['id'] ?? '$idx');
                
                _productService.deleteProduct(idx);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✓ Produk dihapus'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        centerTitle: true,
        actions: [
          // Toggle button untuk switch antara local & HTTP API
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Tooltip(
                message: _useHttpApi ? 'Using API' : 'Using Local',
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _useHttpApi = !_useHttpApi;
                      if (_useHttpApi) {
                        _productsFuture = AdminApiService.fetchProducts();
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _useHttpApi ? Colors.blue : Colors.grey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _useHttpApi ? '🌐 API' : '💾 Local',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: addProduct,
          ),
        ],
      ),
      body: _useHttpApi ? _buildHttpListView() : _buildLocalListView(),
    );
  }

  // Build UI dengan HTTP API
  Widget _buildHttpListView() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _productsFuture = AdminApiService.fetchProducts();
                    });
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text('Tidak ada produk'),
          );
        }

        final products = snapshot.data!;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Data dari HTTP API (GET Request)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return _buildProductCard(product, index);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // Build UI dengan local data
  Widget _buildLocalListView() {
    return products.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag_outlined, size: 60, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text('Tidak ada produk')
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return _buildProductCard(product, index);
            },
          );
  }

  // Widget untuk build product card
  Widget _buildProductCard(Map<String, dynamic> product, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: AssetImage(product['image'] ?? 'assets/images/flower1.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(product['nama']),
        subtitle: Text('Rp ${product['harga']} | Stok: ${product['stok']}'),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              editProduct(index);
            } else if (value == 'delete') {
              deleteProduct(index);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }
}
