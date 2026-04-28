const router = require('express').Router();
const { getPool } = require('../db');

router.get('/', async (req, res) => {
    try {
        const pool = await getPool();
        const r = await pool.request().query(`
            SELECT
                (SELECT COUNT(*) FROM Patients)     AS totalPatients,
                (SELECT COUNT(*) FROM Doctors)      AS totalDoctors,
                (SELECT COUNT(*) FROM Appointments
                 WHERE CAST(Appt_Date AS DATE) = CAST(GETDATE() AS DATE)) AS todayAppointments,
                (SELECT COUNT(*) FROM Invoices WHERE Paid_Status = 0)     AS unpaidInvoices,
                (SELECT COUNT(*) FROM Medications WHERE Stock_Level < 50) AS lowStockMeds;
        `);

        const recent = await pool.request().query(`
            SELECT TOP 10
                a.Appt_ID,
                p.First_Name + ' ' + p.Last_Name  AS Patient,
                d.First_Name + ' ' + d.Last_Name  AS Doctor,
                a.Appt_Date, a.Status
            FROM Appointments a
            JOIN Patients p ON a.Patient_ID = p.Patient_ID
            JOIN Doctors  d ON a.Doctor_ID  = d.Doctor_ID
            ORDER BY a.Appt_Date DESC;
        `);

        res.json({ stats: r.recordset[0], recentAppointments: recent.recordset });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
