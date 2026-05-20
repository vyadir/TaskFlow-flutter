// Pool de conexiones a PostgreSQL. Lee la cadena de conexión de DATABASE_URL
// y termina el proceso si un cliente del pool falla de forma inesperada.
const { Pool } = require('pg');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

pool.on('error', (err) => {
  console.error('Unexpected DB client error', err);
  process.exit(-1);
});

module.exports = pool;
