/**
 * Migration runner for asset-backed-coin-backend
 * Usage: `node src/migrations/runMigrations.js`
 */

import 'dotenv/config';
import fs from 'fs';
import path from 'path';
import mysql from 'mysql2/promise';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Ensure required env variables are set
['DB_HOST', 'DB_USER', 'DB_PASS', 'DB_NAME'].forEach(v => {
  if (!process.env[v]) {
    console.error(`ERROR: ${v} is not set in your .env file`);
    process.exit(1);
  }
});

const run = async () => {
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST,
    port: process.env.DB_PORT || 3306,
    user: process.env.DB_USER,
    password: process.env.DB_PASS,
    multipleStatements: true
  });

  // Ensure DB exists
  const dbName = process.env.DB_NAME;
  await conn.query(
    `CREATE DATABASE IF NOT EXISTS \`${dbName}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci`
  );
  await conn.query(`USE \`${dbName}\``);

  const migrationsDir = __dirname;
  const files = [
    '001_create_users.sql',
    '002_create_assets.sql',
    '003_create_tokens.sql',
    '004_create_transactions.sql',
    '005_create_blocks.sql',
    '006_create_notifications.sql',
    '007_create_wallets.sql',
    '008_create_kyc_logs.sql'
  ];

  for (const f of files) {
    const filePath = path.join(migrationsDir, f);
    if (!fs.existsSync(filePath)) {
      console.warn(`⚠️ Migration file not found: ${f}, skipping.`);
      continue;
    }
    const sql = fs.readFileSync(filePath, 'utf8');
    console.log(`➡️ Running ${f} ...`);
    try {
      await conn.query(sql);
      console.log(`✅ Completed ${f}`);
    } catch (err) {
      console.error(`❌ Error running ${f}:`, err.message);
      throw err;
    }
  }

  console.log('🎉 All migrations completed successfully.');
  await conn.end();
};

run().catch(err => {
  console.error('❌ Migration failed:', err.message);
  process.exit(1);
});

export default run;
