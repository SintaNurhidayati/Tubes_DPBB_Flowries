import 'package:flutter/material.dart';
import '../services/api_service.dart';

class APIExamplePage extends StatefulWidget {
  const APIExamplePage({super.key});

  @override
  State<APIExamplePage> createState() => _APIExamplePageState();
}

class _APIExamplePageState extends State<APIExamplePage> {
  late Future<List<dynamic>> _productsFuture;
  final TextEditingController _reviewController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _productsFuture = ApiService.fetchProducts();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Show Snackbar
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Show Dialog untuk Add Review (HTTP POST)
  void _showAddReviewDialog(String productId) {
    _reviewController.clear();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Ulasan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _reviewController,
                decoration: const InputDecoration(
                  labelText: 'Isi Ulasan',
                  hintText: 'Tuliskan ulasan Anda...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              const Text('Rating: 5/5 ⭐'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_reviewController.text.isEmpty) {
                _showSnackBar('Ulasan tidak boleh kosong', isError: true);
                return;
              }

              try {
                // HTTP POST Request
                await ApiService.addReview(
                  productId: productId,
                  reviewText: _reviewController.text,
                  rating: 5,
                );
                
                _showSnackBar('Ulasan berhasil ditambahkan! ✓');
                Navigator.pop(context);
              } catch (e) {
                _showSnackBar('Error: $e', isError: true);
              }
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

  // Show Bottom Sheet untuk Update Profile (HTTP PUT)
  void _showUpdateProfileSheet() {
    _nameController.clear();
    _emailController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Update Profil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
                  _showSnackBar('Semua field harus diisi', isError: true);
                  return;
                }

                try {
                  // HTTP PUT Request
                  await ApiService.updateUserProfile(
                    userId: '1',
                    name: _nameController.text,
                    email: _emailController.text,
                  );
                  
                  _showSnackBar('Profil berhasil diupdate! ✓');
                  Navigator.pop(context);
                } catch (e) {
                  _showSnackBar('Error: $e', isError: true);
                }
              },
              child: const Text('Simpan'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Integration Demo'),
        backgroundColor: const Color(0xFFFFCDE6),
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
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
                        _productsFuture = ApiService.fetchProducts();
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
              child: Text('Tidak ada data'),
            );
          }

          // Take first 10 items for demo
          List<dynamic> products = snapshot.data!.take(10).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: _showUpdateProfileSheet,
                  icon: const Icon(Icons.person),
                  label: const Text('Update Profil (PUT)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFCDE6),
                    foregroundColor: Colors.black,
                  ),
                ),
              ),
              Expanded(
                // ListView untuk menampilkan data dari API (HTTP GET)
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFCDE6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          'Post #${product['id']}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          product['title'] ?? 'No title',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.arrow_forward),
                        onTap: () {
                          // Show detail
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Post #${product['id']}'),
                              content: SingleChildScrollView(
                                child: Text(product['body'] ?? 'No content'),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Tutup'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddReviewDialog('1');
        },
        backgroundColor: const Color(0xFFFFCDE6),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}
