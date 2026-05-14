const express = require('express');
const router = express.Router();
const pool = require('../config/database');

// POST /api/auth/login - Login dengan email
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email dan password harus diisi'
      });
    }

    const connection = await pool.getConnection();
    const [users] = await connection.query(
      'SELECT * FROM users WHERE email = ?',
      [email]
    );
    connection.release();

    if (users.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah'
      });
    }

    const user = users[0];
    
    // Simple password check (dalam production gunakan bcrypt)
    const passwordMatch = password === (user.password || email.split('@')[0]);

    if (!passwordMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah'
      });
    }

    // Return user data (tanpa password)
    res.json({
      success: true,
      data: {
        id: user.id,
        nama: user.nama,
        email: user.email,
        tipeUser: user.tipeUser,
        noTelepon: user.noTelepon,
        alamat: user.alamat
      },
      message: 'Login berhasil'
    });

  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error saat login',
      error: error.message
    });
  }
});

// POST /api/auth/register - Register user baru
router.post('/register', async (req, res) => {
  try {
    const { nama, email, password, noTelepon, alamat } = req.body;

    if (!nama || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Nama, email, dan password harus diisi'
      });
    }

    const connection = await pool.getConnection();
    
    // Check if email already exists
    const [existingUsers] = await connection.query(
      'SELECT * FROM users WHERE email = ?',
      [email]
    );

    if (existingUsers.length > 0) {
      connection.release();
      return res.status(400).json({
        success: false,
        message: 'Email sudah terdaftar'
      });
    }

    // Insert new user
    const [result] = await connection.query(
      'INSERT INTO users (nama, email, password, noTelepon, alamat, tipeUser) VALUES (?, ?, ?, ?, ?, ?)',
      [nama, email, password, noTelepon, alamat, 'pembeli']
    );
    connection.release();

    res.status(201).json({
      success: true,
      data: {
        id: result.insertId,
        nama,
        email,
        tipeUser: 'pembeli'
      },
      message: 'Registrasi berhasil'
    });

  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error saat registrasi',
      error: error.message
    });
  }
});

module.exports = router;
