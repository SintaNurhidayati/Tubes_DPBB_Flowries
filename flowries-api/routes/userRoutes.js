const express = require('express');
const router = express.Router();
const pool = require('../config/database');

// ENDPOINT 3 (RAFI): GET /api/users - List all users
router.get('/', async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [users] = await connection.query('SELECT id, nama, email, tipeUser, noTelepon, alamat FROM users');
    connection.release();
    res.json({ 
      success: true, 
      data: users,
      message: 'Users retrieved successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error retrieving users',
      error: error.message 
    });
  }
});

// ENDPOINT 4 (RAFI): PUT /api/users/:id - Update user profile/role
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { nama, email, tipeUser, noTelepon, alamat } = req.body;

    const connection = await pool.getConnection();
    
    // Check if user exists
    const [users] = await connection.query('SELECT * FROM users WHERE id = ?', [id]);
    if (users.length === 0) {
      connection.release();
      return res.status(404).json({ 
        success: false, 
        message: 'User not found' 
      });
    }

    // Update user
    await connection.query(
      'UPDATE users SET nama = ?, email = ?, tipeUser = ?, noTelepon = ?, alamat = ? WHERE id = ?',
      [nama || users[0].nama, email || users[0].email, tipeUser || users[0].tipeUser, noTelepon || users[0].noTelepon, alamat || users[0].alamat, id]
    );
    connection.release();

    res.json({ 
      success: true, 
      data: { id, nama, email, tipeUser, noTelepon, alamat },
      message: 'User updated successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error updating user',
      error: error.message 
    });
  }
});

// DELETE /api/users/:id - Delete user
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const connection = await pool.getConnection();
    const [result] = await connection.query('DELETE FROM users WHERE id = ?', [id]);
    connection.release();

    if (result.affectedRows === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'User not found' 
      });
    }

    res.json({ 
      success: true, 
      message: 'User deleted successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error deleting user',
      error: error.message 
    });
  }
});

module.exports = router;
