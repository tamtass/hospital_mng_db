require('dotenv').config();
const express = require('express');
const path    = require('path');

const app = express();
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

app.use('/api/dashboard',   require('./routes/dashboard'));
app.use('/api/patients',    require('./routes/patients'));
app.use('/api/doctors',     require('./routes/doctors'));
app.use('/api/appointments',require('./routes/appointments'));
app.use('/api/departments', require('./routes/departments'));
app.use('/api/medications', require('./routes/medications'));
app.use('/api/reports',     require('./routes/reports'));

// Test DB connection on startup and expose result
const { getPool } = require('./db');
app.get('/api/test', async (req, res) => {
    try {
        const pool = await getPool();
        const r = await pool.request().query('SELECT @@VERSION AS version, DB_NAME() AS db');
        res.json({ ok: true, version: r.recordset[0].version, db: r.recordset[0].db });
    } catch (err) {
        res.status(500).json({ ok: false, error: err.message, code: err.code });
    }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, async () => {
    console.log(`Hospital app → http://localhost:${PORT}`);
    try {
        await getPool();
        console.log('✓ Database connected');
    } catch (err) {
        console.error('✗ Database connection failed:', err.message);
    }
});
