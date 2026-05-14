const express = require('express');
const router = express.Router();
const pool = require('../config/database');

// GET /api/reviews - List reviews by transaction
router.get('/', async (req, res) => {
  try {
    const { transactionId } = req.query;
    
    let query = 'SELECT * FROM reviews';
    let params = [];
    
    if (transactionId) {
      query += ' WHERE transactionId = ?';
      params.push(transactionId);
    }

    const connection = await pool.getConnection();
    const [reviews] = await connection.query(query, params);
    connection.release();
    
    res.json({ 
      success: true, 
      data: reviews,
      message: 'Reviews retrieved successfully'
    });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error retrieving reviews',
      error: error.message 
    });
  }
});

// POST /api/reviews - Create new review
router.post('/', async (req, res) => {
  try {
    const { transactionId, productId, rating, comment } = req.body;
    
    if (!transactionId || !productId || !rating) {
      return res.status(400).json({ 
        success: false, 
        message: 'transactionId, productId, and rating are required' 
      });
    }

    if (rating < 1 || rating > 5) {
      return res.status(400).json({ 
        success: false, 
        message: 'rating must be between 1 and 5' 
      });
    }

    const connection = await pool.getConnection();
    
    try {
      const [result] = await connection.query(
        'INSERT INTO reviews (transactionId, productId, rating, comment) VALUES (?, ?, ?, ?)',
        [transactionId, productId, rating, comment || '']
      );

      // Mark transaction as reviewed
      await connection.query(
        'UPDATE transactions SET reviewAdded = true WHERE id = ?',
        [transactionId]
      );

      connection.release();

      res.status(201).json({ 
        success: true, 
        data: { id: result.insertId, transactionId, productId, rating, comment },
        message: 'Review created successfully'
      });
    } catch (err) {
      connection.release();
      if (err.code === 'ER_DUP_ENTRY') {
        return res.status(400).json({ 
          success: false, 
          message: 'Review already exists for this transaction and product' 
        });
      }
      throw err;
    }
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      message: 'Error creating review',
      error: error.message 
    });
  }
});

module.exports = router;
