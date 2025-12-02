const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const PORT = 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());

// Database connection pool
const pool = mysql.createPool({
  host: 'localhost',
  user: 'root',
  password: 'your_password', // ← CHANGE THIS TO YOUR MYSQL PASSWORD
  database: 'performance_review',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// === EMPLOYEE ENDPOINTS ===

// Get all employees
app.get('/api/employees', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM employees ORDER BY created_at DESC');
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// Add new employee
app.post('/api/employees', async (req, res) => {
  const { name, email, role } = req.body;
  try {
    const [result] = await pool.query(
      'INSERT INTO employees (name, email, role) VALUES (?, ?, ?)',
      [name, email, role]
    );
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// Update employee
app.put('/api/employees/:id', async (req, res) => {
  const { id } = req.params;
  const { name, email, role } = req.body;
  try {
    await pool.query(
      'UPDATE employees SET name = ?, email = ?, role = ? WHERE id = ?',
      [name, email, role, id]
    );
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// Delete employee
app.delete('/api/employees/:id', async (req, res) => {
  const { id } = req.params;
  try {
    await pool.query('DELETE FROM employees WHERE id = ?', [id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// === REVIEW ENDPOINTS ===

// Get all reviews
app.get('/api/reviews', async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT r.*, e.name as employee_name 
      FROM reviews r 
      JOIN employees e ON r.employee_id = e.id 
      ORDER BY r.created_at DESC
    `);
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// Get review by ID
app.get('/api/reviews/:id', async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await pool.query(`
      SELECT r.*, e.name as employee_name 
      FROM reviews r 
      JOIN employees e ON r.employee_id = e.id 
      WHERE r.id = ?
    `, [id]);
    
    if (rows.length === 0) {
      return res.status(404).json({ success: false, error: 'Review not found' });
    }
    
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// Create new review
app.post('/api/reviews', async (req, res) => {
  const { employee_id, title, period, status } = req.body;
  try {
    const [result] = await pool.query(
      'INSERT INTO reviews (employee_id, title, period, status) VALUES (?, ?, ?, ?)',
      [employee_id, title, period, status || 'pending']
    );
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// Update review
app.put('/api/reviews/:id', async (req, res) => {
  const { id } = req.params;
  const { title, period, status } = req.body;
  try {
    await pool.query(
      'UPDATE reviews SET title = ?, period = ?, status = ? WHERE id = ?',
      [title, period, status, id]
    );
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// === ASSIGNMENT ENDPOINTS ===

// Assign reviewer to review
app.post('/api/reviews/:id/assign', async (req, res) => {
  const { id } = req.params;
  const { reviewer_id } = req.body;
  try {
    const [result] = await pool.query(
      'INSERT INTO review_assignments (review_id, reviewer_id, status) VALUES (?, ?, ?)',
      [id, reviewer_id, 'pending']
    );
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// Get assignments for a reviewer
app.get('/api/assignments/reviewer/:reviewerId', async (req, res) => {
  const { reviewerId } = req.params;
  try {
    const [rows] = await pool.query(`
      SELECT 
        ra.id as assignment_id,
        ra.status,
        r.id as review_id,
        r.title,
        r.period,
        e.name as employee_name
      FROM review_assignments ra
      JOIN reviews r ON ra.review_id = r.id
      JOIN employees e ON r.employee_id = e.id
      WHERE ra.reviewer_id = ?
      ORDER BY ra.created_at DESC
    `, [reviewerId]);
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// === FEEDBACK ENDPOINTS ===

// Submit feedback
app.post('/api/reviews/:id/feedback', async (req, res) => {
  const { id } = req.params;
  const { assignment_id, content, rating } = req.body;
  
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();
    
    // Insert feedback
    const [result] = await connection.query(
      'INSERT INTO feedback (assignment_id, content, rating) VALUES (?, ?, ?)',
      [assignment_id, content, rating]
    );
    
    // Update assignment status
    await connection.query(
      'UPDATE review_assignments SET status = ? WHERE id = ?',
      ['completed', assignment_id]
    );
    
    await connection.commit();
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    await connection.rollback();
    res.status(500).json({ success: false, error: err.message });
  } finally {
    connection.release();
  }
});

// Get feedback for a review
app.get('/api/reviews/:id/feedback', async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await pool.query(`
      SELECT 
        f.*,
        e.name as reviewer_name
      FROM feedback f
      JOIN review_assignments ra ON f.assignment_id = ra.id
      JOIN employees e ON ra.reviewer_id = e.id
      WHERE ra.review_id = ?
      ORDER BY f.submitted_at DESC
    `, [id]);
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// Health check
app.get('/api/health', (req, res) => {
  res.json({ success: true, message: 'Server is running' });
});

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});