'use strict';

const { Pool } = require('pg');

function createPool(database, user, password, max = 4) {
  const pool = new Pool({
    host: process.env.PGHOST || 'postgres',
    port: Number(process.env.PGPORT || 5432),
    database: database.toLowerCase(),
    user, password, max,
    idleTimeoutMillis: 30000,
    allowExitOnIdle: true,
    connectionTimeoutMillis: 1500,
    statement_timeout: 4000,
    lock_timeout: 1500,
    idle_in_transaction_session_timeout: 6000
  });
  pool.on('error', error => console.error('PostgreSQL pool:', error.code || error.name));
  return pool;
}

async function withTransaction(pool, begin, run) {
  const client = await pool.connect();
  let rollbackError;
  try {
    await client.query(begin);
    return await run(client);
  } finally {
    try { await client.query('ROLLBACK'); }
    catch (error) { rollbackError = error; }
    client.release(rollbackError);
  }
}

module.exports = { createPool, withTransaction };
