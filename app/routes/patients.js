const router  = require('express').Router();
const { getPool, sql } = require('../db');

router.get('/', async (req, res) => {
    try {
        const pool = await getPool();
        const { search, blood, insurance } = req.query;
        const req2 = pool.request();

        req2.input('SearchTerm',   sql.NVarChar(100), search   || null);
        req2.input('BloodType',    sql.NVarChar(5),   blood    || null);
        req2.input('HasInsurance', sql.Bit,
            insurance === '1' ? 1 : insurance === '0' ? 0 : null);

        const result = await req2.execute('sp_SearchPatients');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

router.get('/:id', async (req, res) => {
    try {
        const pool = await getPool();
        const r = pool.request();
        r.input('PatientID', sql.Int, parseInt(req.params.id));
        const result = await r.execute('sp_GetPatientRecord');
        res.json({
            patient:        result.recordsets[0][0],
            appointments:   result.recordsets[1],
            medicalHistory: result.recordsets[2],
            financials:     result.recordsets[3][0]
        });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

router.post('/', async (req, res) => {
    try {
        const { First_Name, Last_Name, DOB, Gender,
                Contact_Number, Address, Blood_Type, Insurance_Policy_No } = req.body;
        const pool = await getPool();
        const r = pool.request();
        r.input('First_Name',          sql.NVarChar(50),  First_Name);
        r.input('Last_Name',           sql.NVarChar(50),  Last_Name);
        r.input('DOB',                 sql.Date,          DOB);
        r.input('Gender',              sql.NChar(1),      Gender);
        r.input('Contact_Number',      sql.NVarChar(15),  Contact_Number  || null);
        r.input('Address',             sql.NVarChar(200), Address         || null);
        r.input('Blood_Type',          sql.NVarChar(5),   Blood_Type      || null);
        r.input('Insurance_Policy_No', sql.NVarChar(50),  Insurance_Policy_No || null);

        const result = await r.query(`
            INSERT INTO Patients
                (First_Name, Last_Name, DOB, Gender, Contact_Number, Address, Blood_Type, Insurance_Policy_No)
            OUTPUT INSERTED.Patient_ID
            VALUES
                (@First_Name, @Last_Name, @DOB, @Gender, @Contact_Number, @Address, @Blood_Type, @Insurance_Policy_No);
        `);
        res.status(201).json({ Patient_ID: result.recordset[0].Patient_ID });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
