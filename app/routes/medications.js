const router = require('express').Router();
const { getPool } = require('../db');

router.get('/', async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request().query(`
            SELECT
                Med_ID, Med_Name, Manufacturer, Category,
                Unit_Cost, Stock_Level, Expiry_Date,
                CASE
                    WHEN Stock_Level = 0   THEN 'OUT OF STOCK'
                    WHEN Stock_Level < 50  THEN 'CRITICAL'
                    WHEN Stock_Level < 150 THEN 'LOW'
                    ELSE 'ADEQUATE'
                END AS Stock_Status,
                CASE
                    WHEN Expiry_Date < CAST(GETDATE() AS DATE)              THEN 'EXPIRED'
                    WHEN Expiry_Date < DATEADD(MONTH, 3, GETDATE())         THEN 'EXPIRING SOON'
                    ELSE 'OK'
                END AS Expiry_Status
            FROM Medications
            ORDER BY Stock_Level ASC;
        `);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
