const router = require('express').Router();
const { getPool, sql } = require('../db');

router.get('/staff-hierarchy', async (req, res) => {
    try {
        const pool = await getPool();
        const r = pool.request();
        r.input('RootStaffID', sql.Int, null);
        const result = await r.execute('sp_GetStaffHierarchy');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

router.get('/patient-risk', async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request().query(`
            SELECT
                p.First_Name + ' ' + p.Last_Name AS Patient_Name,
                DATEDIFF(YEAR, p.DOB, GETDATE())  AS Age,
                p.Blood_Type,
                latest.Severity,
                CASE
                    WHEN latest.Severity = 'Critical'                       THEN 'HIGH RISK'
                    WHEN latest.Severity = 'Severe'                         THEN 'MEDIUM-HIGH RISK'
                    WHEN DATEDIFF(YEAR, p.DOB, GETDATE()) > 65              THEN 'MEDIUM RISK (Age)'
                    WHEN latest.Severity = 'Moderate'                       THEN 'MEDIUM RISK'
                    ELSE 'LOW RISK'
                END AS Risk_Level
            FROM Patients p
            OUTER APPLY (
                SELECT TOP 1 Severity
                FROM Medical_History
                WHERE Patient_ID = p.Patient_ID
                ORDER BY Treatment_Date DESC
            ) latest
            ORDER BY
                CASE
                    WHEN latest.Severity = 'Critical' THEN 1
                    WHEN latest.Severity = 'Severe'   THEN 2
                    WHEN latest.Severity = 'Moderate' THEN 3
                    ELSE 4
                END;
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

router.get('/overdue-invoices', async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request().query(`
            SELECT
                p.Patient_ID,
                p.First_Name + ' ' + p.Last_Name AS Patient_Name,
                p.Contact_Number,
                COUNT(i.Invoice_ID)              AS Overdue_Count,
                SUM(i.Total_Amount)              AS Total_Overdue
            FROM Patients p
            JOIN Invoices i ON p.Patient_ID = i.Patient_ID
            WHERE i.Paid_Status = 0
              AND i.Due_Date < CAST(GETDATE() AS DATE)
            GROUP BY p.Patient_ID, p.First_Name, p.Last_Name, p.Contact_Number
            ORDER BY Total_Overdue DESC;
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
