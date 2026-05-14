const mysql = require('mysql2/promise');
require('dotenv').config();

const setupDatabase = async () => {
  try {
    console.log('🔧 Setting up Flowries Database...\n');

    // Connect to MySQL without specifying database
    const connection = await mysql.createConnection({
      host: process.env.DB_HOST || 'localhost',
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || '',
      port: process.env.DB_PORT || 3306
    });

    console.log('✅ Connected to MySQL Server\n');

    // Create Database
    console.log('📊 Creating database: flowries_db...');
    await connection.query('CREATE DATABASE IF NOT EXISTS flowries_db');
    console.log('✅ Database created/already exists\n');

    // Select database
    await connection.query('USE flowries_db');

    // Create Users Table
    console.log('👥 Creating users table...');
    await connection.query(`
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
      )
    `);
    console.log('✅ Users table ready\n');

    // Create Products Table
    console.log('🌸 Creating products table...');
    await connection.query(`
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
      )
    `);
    console.log('✅ Products table ready\n');

    // Create Vouchers Table
    console.log('🎟️ Creating vouchers table...');
    await connection.query(`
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
      )
    `);
    console.log('✅ Vouchers table ready\n');

    // Create Transactions Table
    console.log('📦 Creating transactions table...');
    await connection.query(`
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
      )
    `);
    console.log('✅ Transactions table ready\n');

    // Create Transaction Items Table
    console.log('📋 Creating transaction_items table...');
    await connection.query(`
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
      )
    `);
    console.log('✅ Transaction Items table ready\n');

    // Create Reviews Table
    console.log('⭐ Creating reviews table...');
    await connection.query(`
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
      )
    `);
    console.log('✅ Reviews table ready\n');

    // Create Cart Table
    console.log('🛒 Creating carts table...');
    await connection.query(`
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
      )
    `);
    console.log('✅ Carts table ready\n');

    // Insert Users
    console.log('👥 Inserting sample users...');
    await connection.query(`
      INSERT IGNORE INTO users (id, nama, email, tipeUser, noTelepon, alamat) VALUES
      (1, 'Sinta Pembeli', 'sinta@gmail.com', 'pembeli', '081234567890', 'Jl. Pembeli No.1'),
      (2, 'Rafi Admin', 'rafi@gmail.com', 'admin', '081234567891', 'Jl. Admin No.1'),
      (3, 'Salwa Admin', 'salwa@gmail.com', 'admin', '081234567892', 'Jl. Admin No.2'),
      (4, 'Budi Pembeli', 'budi@gmail.com', 'pembeli', '081234567893', 'Jl. Pembeli No.2')
    `);
    console.log('✅ Sample users inserted\n');

    // Insert Products
    console.log('🌸 Inserting sample products...');
    await connection.query(`
      INSERT IGNORE INTO products (id, nama, harga, deskripsi, kategori, stock) VALUES
      (1, 'Bunga Mawar Merah', 50000, 'Rangkaian bunga mawar merah segar', 'Bunga', 20),
      (2, 'Bunga Tulip', 65000, 'Rangkaian bunga tulip pilihan', 'Bunga', 15),
      (3, 'Bunga Matahari', 45000, 'Rangkaian bunga matahari cerah', 'Bunga', 25),
      (4, 'Bunga Lili', 70000, 'Rangkaian bunga lili eksotis', 'Bunga', 10)
    `);
    console.log('✅ Sample products inserted\n');

    // Insert Vouchers
    console.log('🎟️ Inserting sample vouchers...');
    await connection.query(`
      INSERT IGNORE INTO vouchers (id, kode, deskripsi, potongan, syarat, tipe) VALUES
      (1, 'PROMO2024', 'Diskon hingga Rp 50.000', 50000, 100000, 'Nominal'),
      (2, 'GRATIS_ONGKIR', 'Gratis ongkos kirim', 0, 200000, 'Pengiriman'),
      (3, 'LEBARAN', 'Promo Lebaran 30% OFF', 30, 0, 'Diskon')
    `);
    console.log('✅ Sample vouchers inserted\n');

    // Insert Transactions
    console.log('📦 Inserting sample transactions...');
    await connection.query(`
      INSERT IGNORE INTO transactions (id, userId, total, status, metode, alamat, reviewAdded) VALUES
      ('TRX001', 1, 250000, 'selesai', 'Transfer Bank', 'Jl. Pembeli No.1', FALSE),
      ('TRX002', 1, 180000, 'selesai', 'COD', 'Jl. Pembeli No.1', FALSE),
      ('TRX003', 4, 320000, 'diproses', 'Transfer Bank', 'Jl. Pembeli No.2', FALSE),
      ('TRX004', 1, 150000, 'menunggu', 'COD', 'Jl. Pembeli No.1', FALSE)
    `);
    console.log('✅ Sample transactions inserted\n');

    // Insert Transaction Items
    console.log('📋 Inserting transaction items...');
    await connection.query(`
      INSERT IGNORE INTO transaction_items (transactionId, productId, jumlah, harga, warna, jenisKertas, ukuran) VALUES
      ('TRX001', 1, 2, 50000, 'Merah', 'Glossy', 'L'),
      ('TRX001', 3, 1, 45000, 'Kuning', 'Matte', 'M'),
      ('TRX002', 2, 2, 65000, 'Ungu', 'Glossy', 'L'),
      ('TRX003', 4, 1, 70000, 'Putih', 'Matte', 'L'),
      ('TRX003', 1, 2, 50000, 'Merah', 'Glossy', 'M'),
      ('TRX004', 2, 1, 65000, 'Oranye', 'Glossy', 'M')
    `);
    console.log('✅ Transaction items inserted\n');

    // Insert Reviews
    console.log('⭐ Inserting sample reviews...');
    await connection.query(`
      INSERT IGNORE INTO reviews (transactionId, productId, rating, comment) VALUES
      ('TRX001', 1, 5, 'Sangat indah dan segar!'),
      ('TRX001', 3, 4, 'Bagus, tapi warna sedikit berbeda')
    `);
    console.log('✅ Sample reviews inserted\n');

    await connection.end();

    console.log('\n' + '='.repeat(50));
    console.log('✅ DATABASE SETUP COMPLETE!');
    console.log('='.repeat(50));
    console.log('\n📊 Database: flowries_db');
    console.log('👥 Users: 4');
    console.log('🌸 Products: 4');
    console.log('🎟️ Vouchers: 3');
    console.log('📦 Transactions: 4');
    console.log('⭐ Reviews: 2');
    console.log('\n✅ Ready to start API server with: npm run dev\n');

  } catch (error) {
    console.error('❌ Error setting up database:');
    console.error(error.message);
    process.exit(1);
  }
};

setupDatabase();
