const express = require('express');
const router = express.Router();
const pool = require('../config/database');

// ENDPOINT 5 (RAFI): GET /api/vouchers - List all vouchers
router.get('/', async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [vouchers] = await connection.query('SELECT * FROM vouchers');
    connection.release();
    res.json({ 
      success: true, 
      data: vouchers,
      message: 'Vouchers retrieved successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error retrieving vouchers',
      error: error.message 
    });
  }
});

// ENDPOINT 6 (RAFI): POST /api/vouchers - Create new voucher
router.post('/', async (req, res) => {
  try {
    const { kode, deskripsi, potongan, syarat, tipe } = req.body;
    
    if (!kode || !potongan) {
      return res.status(400).json({ 
        success: false, 
        message: 'kode and potongan are required' 
      });
    }

    const connection = await pool.getConnection();
    const [result] = await connection.query(
      'INSERT INTO vouchers (kode, deskripsi, potongan, syarat, tipe) VALUES (?, ?, ?, ?, ?)',
      [kode, deskripsi, potongan, syarat || 0, tipe || 'Nominal']
    );
    connection.release();

    res.status(201).json({ 
      success: true, 
      data: { id: result.insertId, kode, deskripsi, potongan, syarat, tipe },
      message: 'Voucher created successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error creating voucher',
      error: error.message 
    });
  }
});

// ENDPOINT 7 (RAFI): PUT /api/vouchers/:id - Update voucher
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { kode, deskripsi, potongan, syarat, tipe, expired } = req.body;

    const connection = await pool.getConnection();
    
    // Check if voucher exists
    const [vouchers] = await connection.query('SELECT * FROM vouchers WHERE id = ?', [id]);
    if (vouchers.length === 0) {
      connection.release();
      return res.status(404).json({ 
        success: false, 
        message: 'Voucher not found' 
      });
    }

    // Update voucher
    await connection.query(
      'UPDATE vouchers SET kode = ?, deskripsi = ?, potongan = ?, syarat = ?, tipe = ?, expired = ? WHERE id = ?',
      [
        kode || vouchers[0].kode,
        deskripsi || vouchers[0].deskripsi,
        potongan !== undefined ? potongan : vouchers[0].potongan,
        syarat !== undefined ? syarat : vouchers[0].syarat,
        tipe || vouchers[0].tipe,
        expired !== undefined ? expired : vouchers[0].expired,
        id
      ]
    );
    connection.release();

    res.json({ 
      success: true, 
      data: { id, kode, deskripsi, potongan, syarat, tipe, expired },
      message: 'Voucher updated successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error updating voucher',
      error: error.message 
    });
  }
});

// DELETE /api/vouchers/:id - Delete voucher
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const connection = await pool.getConnection();
    const [result] = await connection.query('DELETE FROM vouchers WHERE id = ?', [id]);
    connection.release();

    if (result.affectedRows === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Voucher not found' 
      });
    }

    res.json({ 
      success: true, 
      message: 'Voucher deleted successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error deleting voucher',
      error: error.message 
    });
  }
});

module.exports = router;
