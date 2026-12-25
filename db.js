/* eslint-disable @typescript-eslint/no-require-imports */
// Hostinger MySQL connection helper.
// The application services are being ported from PostgreSQL incrementally;
// this helper keeps the Hostinger connection configuration in one place.
const mysql = require("mysql2/promise");

let pool;

function getPool() {
  if (!pool) {
    if (!process.env.DATABASE_URL) throw new Error("DATABASE_URL is not set");
    pool = mysql.createPool({
      uri: process.env.DATABASE_URL,
      waitForConnections: true,
      connectionLimit: 8,
      enableKeepAlive: true,
      connectTimeout: 8000,
    });
  }
  return pool;
}

module.exports = { getPool };
