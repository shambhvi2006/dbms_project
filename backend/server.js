// ============================================
// Community Health Monitoring & Appointment Management System
// Backend REST API — Node.js + Express + MySQL
// ============================================

const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');

const app = express();

// ============================================
// Middleware
// ============================================

app.use(cors());
app.use(express.json());

// ============================================
// MySQL Connection Pool
// ============================================

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'community_health',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// ============================================
// Patient API Endpoints
// ============================================

// GET /api/patients — return all patients
app.get('/api/patients', async (req, res, next) => {
  try {
    const [rows] = await pool.execute('SELECT * FROM PATIENT');
    res.json(rows);
  } catch (err) {
    next(err);
  }
});

// GET /api/patients/:id — return patient with health records
app.get('/api/patients/:id', async (req, res, next) => {
  try {
    const [patients] = await pool.execute('SELECT * FROM PATIENT WHERE patient_id = ?', [req.params.id]);

    if (patients.length === 0) {
      return res.status(404).json({ error: 'Patient not found' });
    }

    const [healthRecords] = await pool.execute(
      'SELECT * FROM HEALTH_RECORD WHERE patient_id = ? ORDER BY record_date DESC',
      [req.params.id]
    );

    res.json({ patient: patients[0], healthRecords });
  } catch (err) {
    next(err);
  }
});

// POST /api/patients — create a new patient
app.post('/api/patients', async (req, res, next) => {
  try {
    const { name, age, phone, address } = req.body;

    if (!name || age === undefined || age === null || !phone || !address) {
      return res.status(400).json({ error: 'Missing required fields: name, age, phone, address' });
    }

    const [result] = await pool.execute(
      'INSERT INTO PATIENT (name, age, phone, address) VALUES (?, ?, ?, ?)',
      [name, age, phone, address]
    );

    const [created] = await pool.execute('SELECT * FROM PATIENT WHERE patient_id = ?', [result.insertId]);
    res.status(201).json(created[0]);
  } catch (err) {
    next(err);
  }
});

// ============================================
// Doctor API Endpoints
// ============================================

// GET /api/doctors — return all doctors
app.get('/api/doctors', async (req, res, next) => {
  try {
    const [rows] = await pool.execute('SELECT * FROM DOCTOR');
    res.json(rows);
  } catch (err) {
    next(err);
  }
});

// POST /api/doctors — create a new doctor
app.post('/api/doctors', async (req, res, next) => {
  try {
    const { name, specialty, phone, available } = req.body;

    if (!name || !specialty || !phone) {
      return res.status(400).json({ error: 'Missing required fields: name, specialty, phone' });
    }

    const isAvailable = available !== undefined ? available : true;

    const [result] = await pool.execute(
      'INSERT INTO DOCTOR (name, specialty, phone, available) VALUES (?, ?, ?, ?)',
      [name, specialty, phone, isAvailable]
    );

    const [created] = await pool.execute('SELECT * FROM DOCTOR WHERE doctor_id = ?', [result.insertId]);
    res.status(201).json(created[0]);
  } catch (err) {
    next(err);
  }
});

// ============================================
// Appointment API Endpoints
// ============================================

// GET /api/appointments — return all appointments with patient and doctor names (3-table JOIN)
app.get('/api/appointments', async (req, res, next) => {
  try {
    const [rows] = await pool.execute(
      `SELECT a.*, p.name AS patient_name, d.name AS doctor_name
       FROM APPOINTMENT a
       JOIN PATIENT p ON a.patient_id = p.patient_id
       JOIN DOCTOR d ON a.doctor_id = d.doctor_id
       ORDER BY a.appt_date DESC, a.appt_time DESC`
    );
    res.json(rows);
  } catch (err) {
    next(err);
  }
});

// POST /api/appointments — book an appointment via stored procedure
app.post('/api/appointments', async (req, res, next) => {
  try {
    const { patient_id, doctor_id, appt_date, appt_time } = req.body;

    await pool.execute('CALL proc_book_appointment(?, ?, ?, ?)', [
      patient_id, doctor_id, appt_date, appt_time
    ]);

    res.status(201).json({ message: 'Appointment booked successfully' });
  } catch (err) {
    if (err.sqlState === '45000') {
      return res.status(409).json({ error: err.message });
    }
    next(err);
  }
});

// PUT /api/appointments/:id/cancel — cancel an appointment via stored procedure
app.put('/api/appointments/:id/cancel', async (req, res, next) => {
  try {
    await pool.execute('CALL proc_cancel_appointment(?)', [req.params.id]);
    res.json({ message: 'Appointment cancelled successfully' });
  } catch (err) {
    if (err.sqlState === '45000') {
      return res.status(404).json({ error: err.message });
    }
    next(err);
  }
});

// ============================================
// Health Record API Endpoints
// ============================================

// POST /api/health-records — create a new health record
app.post('/api/health-records', async (req, res, next) => {
  try {
    const { patient_id, vitals_bp, vitals_glucose, record_date, notes } = req.body;

    if (!patient_id || vitals_bp === undefined || vitals_bp === null || vitals_glucose === undefined || vitals_glucose === null || !record_date) {
      return res.status(400).json({ error: 'Missing required fields: patient_id, vitals_bp, vitals_glucose, record_date' });
    }

    const [result] = await pool.execute(
      'INSERT INTO HEALTH_RECORD (patient_id, vitals_bp, vitals_glucose, record_date, notes) VALUES (?, ?, ?, ?, ?)',
      [patient_id, vitals_bp, vitals_glucose, record_date, notes || null]
    );

    const [created] = await pool.execute('SELECT * FROM HEALTH_RECORD WHERE record_id = ?', [result.insertId]);
    res.status(201).json(created[0]);
  } catch (err) {
    if (err.errno === 1452) {
      return res.status(400).json({ error: 'Invalid patient_id: patient does not exist' });
    }
    next(err);
  }
});

// GET /api/health-records/:patient_id — return health records for a patient
app.get('/api/health-records/:patient_id', async (req, res, next) => {
  try {
    const [rows] = await pool.execute(
      'SELECT * FROM HEALTH_RECORD WHERE patient_id = ? ORDER BY record_date DESC',
      [req.params.patient_id]
    );
    res.json(rows);
  } catch (err) {
    next(err);
  }
});

// ============================================
// Alert API Endpoints
// ============================================

// GET /api/alerts — return all alerts with patient names
app.get('/api/alerts', async (req, res, next) => {
  try {
    const [rows] = await pool.execute(
      `SELECT a.*, p.name AS patient_name
       FROM ALERTS a
       JOIN PATIENT p ON a.patient_id = p.patient_id
       ORDER BY a.created_at DESC`
    );
    res.json(rows);
  } catch (err) {
    next(err);
  }
});

// ============================================
// Report API Endpoints
// ============================================

// GET /api/reports/vitals — return PatientVitals VIEW results
app.get('/api/reports/vitals', async (req, res, next) => {
  try {
    const [rows] = await pool.execute('SELECT * FROM PatientVitals');
    res.json(rows);
  } catch (err) {
    next(err);
  }
});

// GET /api/reports/high-glucose — return patients with avg glucose > 150
app.get('/api/reports/high-glucose', async (req, res, next) => {
  try {
    const [rows] = await pool.execute(
      `SELECT p.patient_id, p.name, ROUND(AVG(h.vitals_glucose), 1) AS avg_glucose
       FROM PATIENT p
       JOIN HEALTH_RECORD h ON p.patient_id = h.patient_id
       GROUP BY p.patient_id, p.name
       HAVING AVG(h.vitals_glucose) > 150`
    );
    res.json(rows);
  } catch (err) {
    next(err);
  }
});

// POST /api/reports/generate-summary — generate health summary via stored procedure
app.post('/api/reports/generate-summary', async (req, res, next) => {
  try {
    await pool.execute('CALL proc_generate_health_summary()');
    res.json({ message: 'Health summary generated successfully' });
  } catch (err) {
    next(err);
  }
});

// ============================================
// Global Error Handler
// ============================================

app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'Internal server error' });
});

// ============================================
// Start Server
// ============================================

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

module.exports = app;
