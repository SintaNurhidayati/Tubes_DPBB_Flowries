const express = require('express');
const router = express.Router();
const pool = require('../config/database');

// ENDPOINT 1 (SALWA): GET /api/products - List all products
router.get('/', async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [products] = await connection.query('SELECT * FROM products');
    connection.release();
    res.json({ 
      success: true, 
      data: products,
      message: 'Products retrieved successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error retrieving products',
      error: error.message 
    });
  }
});

// ENDPOINT 2 (SALWA): POST /api/products - Create new product
router.post('/', async (req, res) => {
  try {
    const { nama, harga, deskripsi, kategori, stock, image } = req.body;
    
    if (!nama || !harga) {
      return res.status(400).json({ 
        success: false, 
        message: 'nama and harga are required' 
      });
    }

    const connection = await pool.getConnection();
    const [result] = await connection.query(
      'INSERT INTO products (nama, harga, deskripsi, kategori, stock, image) VALUES (?, ?, ?, ?, ?, ?)',
      [nama, harga, deskripsi, kategori, stock || 0, image]
    );
    connection.release();

    res.status(201).json({ 
      success: true, 
      data: { id: result.insertId, nama, harga, deskripsi, kategori, stock },
      message: 'Product created successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error creating product',
      error: error.message 
    });
  }
});

module.exports = router;
