# 🌸 Flowries API - Backend Server

**E-Commerce Flower Delivery Application Backend**

API server untuk aplikasi Flowries menggunakan Node.js + Express + MySQL

## 📋 Struktur Tim & HTTP Requests

### ✅ 9 HTTP Requests Total (3 per orang):

#### 👩‍💼 **SINTA** - Pembeli (katalog_produk, lihat_voucher, pembayaran)
1. **GET /api/products** - Lihat katalog produk
2. **GET /api/vouchers** - Lihat daftar voucher
3. **POST /api/transactions** - Buat transaksi/pesanan baru

#### 👨‍💼 **RAFI** - Admin (profil_pembeli, kelola_voucher, akun_pembeli)
4. **GET /api/users** - Lihat semua user
5. **POST /api/vouchers** - Tambah voucher baru
6. **PUT /api/users/:id** - Update profil/role user

#### 👩‍💼 **SALWA** - Admin (kelola_produk, kelola_transaksi, riwayat_transaksi)
7. **POST /api/products** - Tambah produk baru
8. **GET /api/transactions** - Lihat semua transaksi
9. **PUT /api/transactions/:id** - Update status transaksi

---

## 🚀 Cara Setup & Menjalankan

### 1. Prerequisites
- Node.js (v14+)
- MySQL Server (running)
- npm atau yarn

### 2. Instalasi Dependencies
```bash
cd flowries-api
npm install
```

### 3. Setup Database
```bash
# Buka MySQL command line atau MySQL Workbench
mysql -u root -p

# Jalankan script schema
SOURCE database/schema.sql;
```

### 4. Konfigurasi Environment
Edit file `.env`:
```env
PORT=3000
NODE_ENV=development
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=
DB_NAME=flowries_db
DB_PORT=3306
```

### 5. Jalankan Server
```bash
# Development mode dengan hot-reload
npm run dev

# Atau production mode
npm start
```

Server akan berjalan di: **http://localhost:3000**

---

## 📡 API Endpoints

### Health Check
```
GET /api/health
Response: { status: "OK", message: "Flowries API is running" }
```

### Products (Katalog)
```
GET    /api/products           - List semua produk
POST   /api/products           - Tambah produk baru
```

### Users (Manajemen User)
```
GET    /api/users              - List semua user
PUT    /api/users/:id          - Update user
DELETE /api/users/:id          - Delete user
```

### Vouchers (Kupon Diskon)
```
GET    /api/vouchers           - List semua voucher
POST   /api/vouchers           - Tambah voucher baru
PUT    /api/vouchers/:id       - Update voucher
DELETE /api/vouchers/:id       - Delete voucher
```

### Transactions (Pesanan)
```
GET    /api/transactions       - List semua transaksi
POST   /api/transactions       - Buat transaksi baru
PUT    /api/transactions/:id   - Update status transaksi
```

### Reviews (Ulasan)
```
GET    /api/reviews            - List reviews (filter by transactionId)
POST   /api/reviews            - Tambah review baru
```

---

## 📊 Database Schema

### Users Table
```sql
- id (PK)
- nama
- email (UNIQUE)
- tipeUser (pembeli | admin)
- noTelepon
- alamat
- password
- created_at, updated_at
```

### Products Table
```sql
- id (PK)
- nama
- harga
- deskripsi
- kategori
- stock
- image
- created_at, updated_at
```

### Vouchers Table
```sql
- id (PK)
- kode (UNIQUE)
- deskripsi
- potongan
- syarat
- tipe (Nominal | Pengiriman | Diskon)
- expired (boolean)
- created_at, updated_at
```

### Transactions Table
```sql
- id (PK)
- userId (FK)
- total
- status (menunggu | diproses | selesai | dibatalkan)
- metode
- tanggal
- alamat
- reviewAdded (boolean)
- created_at, updated_at
```

### Transaction Items Table
```sql
- id (PK)
- transactionId (FK)
- productId (FK)
- jumlah
- harga
- warna
- jenisKertas
- ukuran
```

### Reviews Table
```sql
- id (PK)
- transactionId (FK)
- productId (FK)
- rating (1-5)
- comment
- tanggal
- created_at
- UNIQUE(transactionId, productId)
```

---

## 🧪 Testing dengan Postman

### Import Koleksi
1. Buka Postman
2. Klik **Import**
3. Pilih file **Postman_Collection.json** di folder project
4. Collection akan otomatis ter-import dengan semua 9 endpoints

### Test Endpoints
1. Pastikan server berjalan: `npm run dev`
2. Buka collection **Flowries API**
3. Klik endpoint yang ingin di-test
4. Klik tombol **Send**
5. Lihat response dan status code

---

## 📝 Contoh Request & Response

### 1. GET /api/products
**Request:**
```
GET http://localhost:3000/api/products
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "nama": "Bunga Mawar Merah",
      "harga": 50000,
      "deskripsi": "Rangkaian bunga mawar merah segar",
      "kategori": "Bunga",
      "stock": 20
    }
  ],
  "message": "Products retrieved successfully"
}
```

### 2. POST /api/transactions
**Request:**
```json
POST http://localhost:3000/api/transactions

{
  "id": "TRX005",
  "userId": 1,
  "total": 250000,
  "metode": "Transfer Bank",
  "alamat": "Jl. Pembeli No.1",
  "items": [
    {
      "productId": 1,
      "jumlah": 2,
      "harga": 50000,
      "warna": "Merah",
      "jenisKertas": "Glossy",
      "ukuran": "L"
    }
  ]
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "TRX005",
    "userId": 1,
    "total": 250000,
    "metode": "Transfer Bank",
    "alamat": "Jl. Pembeli No.1"
  },
  "message": "Transaction created successfully"
}
```

### 3. PUT /api/transactions/TRX001
**Request:**
```json
PUT http://localhost:3000/api/transactions/TRX001

{
  "status": "diproses"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "TRX001",
    "status": "diproses",
    "reviewAdded": false
  },
  "message": "Transaction updated successfully"
}
```

---

## 🔗 Integrasi dengan Flutter App

Untuk menghubungkan Flutter app dengan backend:

1. **Update AdminApiService** untuk point ke `http://localhost:3000`
2. **Replace in-memory calls** dengan HTTP requests
3. **Test endpoints** di Postman terlebih dahulu
4. **Implement error handling** untuk network issues

---

## 📦 Project Structure
```
flowries-api/
├── server.js              # Entry point
├── package.json          # Dependencies
├── .env                  # Environment variables
├── config/
│   └── database.js       # MySQL connection
├── routes/
│   ├── productRoutes.js
│   ├── userRoutes.js
│   ├── voucherRoutes.js
│   ├── transactionRoutes.js
│   └── reviewRoutes.js
├── database/
│   └── schema.sql        # Database schema
└── Postman_Collection.json # API testing
```

---

## ✅ Checklist Implementasi

- [x] Server setup dengan Express
- [x] MySQL database configuration
- [x] Database schema dengan 6 tables
- [x] 9 API endpoints implementation
- [x] Request/Response handlers
- [x] Error handling
- [x] Postman collection documentation
- [ ] Flutter HTTP integration
- [ ] Testing semua endpoints
- [ ] Documentation lengkap

---

## 🐛 Troubleshooting

### Error: Cannot connect to database
```
Pastikan:
1. MySQL server running
2. Database 'flowries_db' sudah di-create
3. Credentials di .env benar
```

### Error: Port 3000 already in use
```
Ubah PORT di .env atau:
lsof -i :3000
kill -9 <PID>
```

### Error: Module not found
```
npm install
```

---

## 📞 API Support & Notes

- Semua responses menggunakan format JSON
- Error responses include error message dan status
- Database uses MySQL with proper foreign keys
- Status transaksi workflow: menunggu → diproses → selesai
- Reviews hanya bisa dibuat setelah transaksi selesai
- Review unique per transaction + product (tidak boleh duplicate)

---

**Status:** ✅ Ready for Integration with Flutter App

**Last Updated:** 2024
