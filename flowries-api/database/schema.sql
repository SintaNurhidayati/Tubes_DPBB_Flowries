-- Create Database
CREATE DATABASE IF NOT EXISTS flowries_db;
USE flowries_db;

-- Users Table
CREATE TABLE IF NOT EXISTS users (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  tipeUser ENUM('pembeli', 'admin') DEFAULT 'pembeli',
  noTelepon VARCHAR(15),
  alamat TEXT,
  password VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Products Table
CREATE TABLE IF NOT EXISTS products (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nama VARCHAR(200) NOT NULL,
  harga INT NOT NULL,
  deskripsi TEXT,
  image VARCHAR(255),
  kategori VARCHAR(50),
  stock INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Vouchers Table
CREATE TABLE IF NOT EXISTS vouchers (
  id INT PRIMARY KEY AUTO_INCREMENT,
  kode VARCHAR(50) UNIQUE NOT NULL,
  deskripsi VARCHAR(255),
  potongan INT NOT NULL,
  syarat INT DEFAULT 0,
  tipe ENUM('Nominal', 'Pengiriman', 'Diskon') DEFAULT 'Nominal',
  expired BOOLEAN DEFAULT FALSE,
  claim_count INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Transactions Table
CREATE TABLE IF NOT EXISTS transactions (
  id VARCHAR(50) PRIMARY KEY,
  userId INT NOT NULL,
  total INT NOT NULL,
  status ENUM('menunggu', 'diproses', 'selesai', 'dibatalkan') DEFAULT 'menunggu',
  metode VARCHAR(50),
  tanggal DATETIME DEFAULT CURRENT_TIMESTAMP,
  alamat TEXT,
  reviewAdded BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
);

-- Transaction Items Table
CREATE TABLE IF NOT EXISTS transaction_items (
  id INT PRIMARY KEY AUTO_INCREMENT,
  transactionId VARCHAR(50) NOT NULL,
  productId INT NOT NULL,
  jumlah INT NOT NULL,
  harga INT NOT NULL,
  warna VARCHAR(100),
  jenisKertas VARCHAR(100),
  ukuran VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (transactionId) REFERENCES transactions(id) ON DELETE CASCADE,
  FOREIGN KEY (productId) REFERENCES products(id) ON DELETE RESTRICT
);

-- Reviews Table
CREATE TABLE IF NOT EXISTS reviews (
  id INT PRIMARY KEY AUTO_INCREMENT,
  transactionId VARCHAR(50) NOT NULL,
  productId INT NOT NULL,
  rating INT CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  tanggal DATETIME DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (transactionId) REFERENCES transactions(id) ON DELETE CASCADE,
  FOREIGN KEY (productId) REFERENCES products(id) ON DELETE RESTRICT,
  UNIQUE KEY unique_review (transactionId, productId)
);

-- Cart Table
CREATE TABLE IF NOT EXISTS carts (
  id INT PRIMARY KEY AUTO_INCREMENT,
  userId INT NOT NULL,
  productId INT NOT NULL,
  jumlah INT DEFAULT 1,
  warna VARCHAR(100),
  jenisKertas VARCHAR(100),
  ukuran VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (productId) REFERENCES products(id) ON DELETE CASCADE
);

-- Insert Initial Data
INSERT INTO users (nama, email, tipeUser, noTelepon, alamat) VALUES
('Sinta Pembeli', 'sinta@gmail.com', 'pembeli', '081234567890', 'Jl. Pembeli No.1'),
('Rafi Admin', 'rafi@gmail.com', 'admin', '081234567891', 'Jl. Admin No.1'),
('Salwa Admin', 'salwa@gmail.com', 'admin', '081234567892', 'Jl. Admin No.2'),
('Budi Pembeli', 'budi@gmail.com', 'pembeli', '081234567893', 'Jl. Pembeli No.2');

INSERT INTO products (nama, harga, deskripsi, kategori, stock) VALUES
('Bunga Mawar Merah', 50000, 'Rangkaian bunga mawar merah segar', 'Bunga', 20),
('Bunga Tulip', 65000, 'Rangkaian bunga tulip pilihan', 'Bunga', 15),
('Bunga Matahari', 45000, 'Rangkaian bunga matahari cerah', 'Bunga', 25),
('Bunga Lili', 70000, 'Rangkaian bunga lili eksotis', 'Bunga', 10);

INSERT INTO vouchers (kode, deskripsi, potongan, syarat, tipe) VALUES
('PROMO2024', 'Diskon hingga Rp 50.000', 50000, 100000, 'Nominal'),
('GRATIS_ONGKIR', 'Gratis ongkos kirim', 0, 200000, 'Pengiriman'),
('LEBARAN', 'Promo Lebaran 30% OFF', 30, 0, 'Diskon');

INSERT INTO transactions (id, userId, total, status, metode, alamat, reviewAdded) VALUES
('TRX001', 1, 250000, 'selesai', 'Transfer Bank', 'Jl. Pembeli No.1', FALSE),
('TRX002', 1, 180000, 'selesai', 'COD', 'Jl. Pembeli No.1', FALSE),
('TRX003', 4, 320000, 'diproses', 'Transfer Bank', 'Jl. Pembeli No.2', FALSE),
('TRX004', 1, 150000, 'menunggu', 'COD', 'Jl. Pembeli No.1', FALSE);

INSERT INTO transaction_items (transactionId, productId, jumlah, harga, warna, jenisKertas, ukuran) VALUES
('TRX001', 1, 2, 50000, 'Merah', 'Glossy', 'L'),
('TRX001', 3, 1, 45000, 'Kuning', 'Matte', 'M'),
('TRX002', 2, 2, 65000, 'Ungu', 'Glossy', 'L'),
('TRX003', 4, 1, 70000, 'Putih', 'Matte', 'L'),
('TRX003', 1, 2, 50000, 'Merah', 'Glossy', 'M'),
('TRX004', 2, 1, 65000, 'Oranye', 'Glossy', 'M');

INSERT INTO reviews (transactionId, productId, rating, comment) VALUES
('TRX001', 1, 5, 'Sangat indah dan segar!'),
('TRX001', 3, 4, 'Bagus, tapi warna sedikit berbeda');
