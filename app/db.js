require('dotenv').config();
const sql = require('mssql');

const config = {
    server:   process.env.DB_SERVER || 'localhost',
    database: process.env.DB_NAME   || 'HospitalDB',
    user:     process.env.DB_USER,
    password: process.env.DB_PASS,
    options: {
        encrypt:               process.env.DB_ENCRYPT === 'true',
        trustServerCertificate: true,
        enableArithAbort:      true
    },
    pool: { max: 10, min: 0, idleTimeoutMillis: 30000 }
};

let pool;

async function getPool() {
    if (!pool) pool = await sql.connect(config);
    return pool;
}

module.exports = { getPool, sql };
