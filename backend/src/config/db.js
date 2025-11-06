// src/config/db.js
import { Sequelize } from "sequelize";
import 'dotenv/config'; // align with runMigrations.js style

// Ensure required env variables are set
['DB_HOST', 'DB_USER', 'DB_PASS', 'DB_NAME'].forEach(v => {
  if (!process.env[v]) {
    console.error(`ERROR: ${v} is not set in your .env file`);
    process.exit(1);
  }
});

// -------------------------------
// MySQL Configuration
// -------------------------------
const DB_NAME = process.env.DB_NAME;
const DB_USER = process.env.DB_USER;
const DB_PASS = process.env.DB_PASS;
const DB_HOST = process.env.DB_HOST;
const DB_PORT = process.env.DB_PORT || 3306;

// -------------------------------
// Sequelize Initialization
// -------------------------------
const sequelize = new Sequelize(DB_NAME, DB_USER, DB_PASS, {
  host: DB_HOST,
  port: DB_PORT,
  dialect: "mysql",
  timezone: "+03:00",
  logging: false,
  pool: {
    max: 10,
    min: 0,
    acquire: 30000,
    idle: 10000,
  },
});

// -------------------------------
// Test Connection (Optional)
// -------------------------------
export async function testConnection() {
  try {
    await sequelize.authenticate();
    console.log("✅ Database connection successful.");
  } catch (error) {
    console.error("❌ Unable to connect to the database:", error.message);
    process.exit(1); // stop app if DB connection fails
  }
}

// -------------------------------
// Default Export
// -------------------------------
export default sequelize;
