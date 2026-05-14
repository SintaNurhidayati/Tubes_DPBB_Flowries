import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home_pembeli.dart';
import 'pages/katalog_produk.dart';
import 'pages/detail_produk_page.dart';
import 'pages/keranjang_page_new.dart';
import 'pages/pembayaran_page_new.dart';
import 'pages/riwayat_transaksi.dart';
import 'pages/detail_transaksi_page.dart';
import 'pages/tambah_ulasan_page.dart';
import 'pages/profil_pembeli.dart';
import 'pages/daftar_ulasan.dart';
import 'pages/lihat_voucher_page.dart';
import 'pages/admin_dashboard_page.dart';
import 'pages/akun_pembeli_page.dart';
import 'pages/kelola_produk.dart';
import 'pages/kelola_voucher.dart';
import 'pages/kelola_transaksi.dart';
import 'pages/lihat_ulasan.dart';
import 'pages/api_example_page.dart';
import 'pages/tambah_produk_page.dart';
import 'pages/tambah_voucher_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlowriesApp());
}

class FlowriesApp extends StatelessWidget {
  const FlowriesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Flowries Bouquet",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 245, 244, 244),
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const LoginPage(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
      },
      onGenerateRoute: (settings) {
        // Routes untuk Pembeli
        if (settings.name == '/customer-home') {
          return MaterialPageRoute(builder: (context) => const HomePembeli());
        }
        if (settings.name == '/katalog') {
          return MaterialPageRoute(builder: (context) => const KatalogProduk());
        }
        if (settings.name == '/detail-produk') {
          final product = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
            builder: (context) => DetailProdukPage(product: product),
            settings: settings,
          );
        }
        if (settings.name == '/keranjang') {
          return MaterialPageRoute(builder: (context) => const KeranjangPage());
        }
        if (settings.name == '/pembayaran') {
          return MaterialPageRoute(
            builder: (context) => const PembayaranPage(),
          );
        }
        if (settings.name == '/riwayat') {
          return MaterialPageRoute(
            builder: (context) => const RiwayatTransaksiPage(),
          );
        }
        if (settings.name == '/detail-transaksi') {
          return MaterialPageRoute(
            builder: (context) => const DetailTransaksiPage(),
            settings: settings,
          );
        }
        if (settings.name == '/tambah-ulasan') {
          return MaterialPageRoute(
            builder: (context) => const TambahUlasanPage(),
          );
        }
        if (settings.name == '/profil-pembeli') {
          return MaterialPageRoute(builder: (context) => const ProfilPembeli());
        }
        if (settings.name == '/daftar-ulasan') {
          return MaterialPageRoute(
            builder: (context) => const DaftarUlasanPage(),
          );
        }
        if (settings.name == '/lihat-voucher') {
          return MaterialPageRoute(
            builder: (context) => const LihatVoucherPage(),
          );
        }

        // Routes untuk Admin
        if (settings.name == '/admin-dashboard') {
          return MaterialPageRoute(
            builder: (context) => const AdminDashboardPage(),
          );
        }
        if (settings.name == '/kelola-produk') {
          return MaterialPageRoute(builder: (context) => const KelolaProduk());
        }
        if (settings.name == '/kelola-voucher') {
          return MaterialPageRoute(
            builder: (context) => const KelolaVoucherPage(),
          );
        }
        if (settings.name == '/kelola-transaksi') {
          return MaterialPageRoute(
            builder: (context) => const KelolaTransaksi(),
          );
        }
        if (settings.name == '/lihat-ulasan') {
          return MaterialPageRoute(builder: (context) => const LihatUlasan());
        }
        if (settings.name == '/api-example') {
          return MaterialPageRoute(
            builder: (context) => const APIExamplePage(),
          );
        }
        if (settings.name == '/tambah-produk') {
          return MaterialPageRoute(
            builder: (context) => const TambahProdukPage(),
          );
        }
        if (settings.name == '/tambah-voucher') {
          return MaterialPageRoute(
            builder: (context) => const TambahVoucherPage(),
          );
        }
        // Admin - daftar akun pembeli
        if (settings.name == '/akun-pembeli') {
          return MaterialPageRoute(
            builder: (context) => const AkunPembeliPage(),
          );
        }

        return null;
      },
    );
  }
}
