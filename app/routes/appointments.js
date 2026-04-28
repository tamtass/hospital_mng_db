const router = require('express').Router();
const { getPool, sql } = require('../db');

router.get('/', async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request().query(`
            SELECT
                a.Appt_ID,
                p.First_Name + ' ' + p.Last_Name AS Patient,
                d.First_Name + ' ' + d.Last_Name AS Doctor,
                d.Specialization,
                dep.Dept_Name,
                a.Appt_Date,
                a.Status,
                r.Room_Number,
                a.Notes
            FROM Appointments a
            JOIN Patients    p   ON a.Patient_ID = p.Patient_ID
            JOIN Doctors     d   ON a.Doctor_ID  = d.Doctor_ID
            JOIN Departments dep ON d.Dept_ID    = dep.Dept_ID
            LEFT JOIN Rooms  r   ON a.Room_ID    = r.Room_ID
            ORDER BY a.Appt_Date DESC;
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

router.post('/', async (req, res) => {
    try {
        const { PatientID, DoctorID, ApptDate, Notes } = req.body;
        const pool = await getPool();
        const r = pool.request();
        r.input('PatientID', sql.Int,          parseInt(PatientID));
        r.input('DoctorID',  sql.Int,          parseInt(DoctorID));
        r.input('ApptDate',  sql.DateTime,     new Date(ApptDate));
        r.input('Notes',     sql.NVarChar(sql.MAX), Notes || null);
        r.output('ApptID',   sql.Int);

        const result = await r.execute('sp_ScheduleAppointment');
        res.status(201).json({ Appt_ID: result.output.ApptID });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
