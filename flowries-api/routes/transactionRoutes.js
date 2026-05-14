const express = require('express');
const router = express.Router();
const pool = require('../config/database');

// ENDPOINT 8 (SALWA): GET /api/transactions - List all transactions
router.get('/', async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [transactions] = await connection.query(`
      SELECT t.*, u.nama as userName 
      FROM transactions t 
      LEFT JOIN users u ON t.userId = u.id
      ORDER BY t.created_at DESC
    `);
    connection.release();
    res.json({ 
      success: true, 
      data: transactions,
      message: 'Transactions retrieved successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error retrieving transactions',
      error: error.message 
    });
  }
});

// ENDPOINT 9 (SALWA): PUT /api/transactions/:id - Update transaction status
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { status, reviewAdded } = req.body;

    if (!status) {
      return res.status(400).json({ 
        success: false, 
        message: 'status is required' 
      });
    }

    const validStatuses = ['menunggu', 'diproses', 'selesai', 'dibatalkan'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ 
        success: false, 
        message: 'Invalid status value' 
      });
    }

    const connection = await pool.getConnection();
    
    // Check if transaction exists
    const [transactions] = await connection.query('SELECT * FROM transactions WHERE id = ?', [id]);
    if (transactions.length === 0) {
      connection.release();
      return res.status(404).json({ 
        success: false, 
        message: 'Transaction not found' 
      });
    }

    // Update transaction
    await connection.query(
      'UPDATE transactions SET status = ?, reviewAdded = ? WHERE id = ?',
      [status, reviewAdded !== undefined ? reviewAdded : transactions[0].reviewAdded, id]
    );
    connection.release();

    res.json({ 
      success: true, 
      data: { id, status, reviewAdded },
      message: 'Transaction updated successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error updating transaction',
      error: error.message 
    });
  }
});

// Additional: POST /api/transactions - Create new transaction
router.post('/', async (req, res) => {
  try {
    const { id, userId, total, metode, alamat, items } = req.body;
    
    if (!id || !userId || !total) {
      return res.status(400).json({ 
        success: false, 
        message: 'id, userId, and total are required' 
      });
    }

    const connection = await pool.getConnection();
    
    // Insert transaction
    await connection.query(
      'INSERT INTO transactions (id, userId, total, metode, alamat, status) VALUES (?, ?, ?, ?, ?, ?)',
      [id, userId, total, metode || 'Transfer Bank', alamat, 'menunggu']
    );

    // Insert transaction items if provided
    if (items && items.length > 0) {
      for (const item of items) {
        await connection.query(
          'INSERT INTO transaction_items (transactionId, productId, jumlah, harga, warna, jenisKertas, ukuran) VALUES (?, ?, ?, ?, ?, ?, ?)',
          [id, item.productId, item.jumlah, item.harga, item.warna, item.jenisKertas, item.ukuran]
        );
      }
    }

    connection.release();

    res.status(201).json({ 
      success: true, 
      data: { id, userId, total, metode, alamat },
      message: 'Transaction created successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error creating transaction',
      error: error.message 
    });
  }
});

module.exports = router;
