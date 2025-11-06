// src/config/env.js
import 'dotenv/config'; // consistent with runMigrations.js

// Ensure required env variables are set
['DB_HOST', 'DB_USER', 'DB_PASS', 'DB_NAME'].forEach(v => {
  if (!process.env[v]) {
    console.error(`ERROR: ${v} is not set in your .env file`);
    process.exit(1);
  }
});

const config = {
  // Application
  NODE_ENV: process.env.NODE_ENV || "development",
  PORT: process.env.PORT || 4000,

  // Database
  DB_HOST: process.env.DB_HOST,
  DB_USER: process.env.DB_USER,
  DB_PASS: process.env.DB_PASS,
  DB_NAME: process.env.DB_NAME,
  DB_PORT: process.env.DB_PORT || 3306,

  // JWT
  JWT_SECRET: process.env.JWT_SECRET || "supersecretkey",
  JWT_EXPIRY: process.env.JWT_EXPIRY || "1d",

  // Uploads
  UPLOAD_DIR: process.env.UPLOAD_DIR || "uploads",
};

export default config;
