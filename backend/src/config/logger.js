// src/config/logger.js
import 'dotenv/config'; // consistent with other configs
import { createLogger, transports, format } from "winston";
import path from "path";
import fs from "fs";

// -------------------------------
// Ensure log directory exists
// -------------------------------
const LOG_DIR = path.resolve("logs");
if (!fs.existsSync(LOG_DIR)) {
  fs.mkdirSync(LOG_DIR, { recursive: true });
}

// -------------------------------
// Log formatting
// -------------------------------
const logFormat = format.combine(
  format.timestamp({ format: "YYYY-MM-DD HH:mm:ss" }),
  format.errors({ stack: true }),
  format.printf(({ level, message, timestamp, stack }) =>
    stack
      ? `[${timestamp}] ${level}: ${stack}`
      : `[${timestamp}] ${level}: ${message}`
  )
);

// -------------------------------
// Logger instance
// -------------------------------
const logger = createLogger({
  level: process.env.LOG_LEVEL || "info",
  transports: [
    new transports.Console({
      format: format.combine(format.colorize(), logFormat),
    }),
    new transports.File({
      filename: path.join(LOG_DIR, "app.log"),
      level: "info",
      maxsize: 5 * 1024 * 1024,
      maxFiles: 5,
      format: format.combine(format.timestamp(), format.json()),
    }),
    new transports.File({
      filename: path.join(LOG_DIR, "error.log"),
      level: "error",
      maxsize: 5 * 1024 * 1024,
      maxFiles: 3,
      format: format.combine(format.timestamp(), format.json()),
    }),
  ],
});

// -------------------------------
// Handle logging failures
// -------------------------------
logger.on("error", (err) => {
  console.error("❌ Logger Error:", err);
});

// -------------------------------
// Export default
// -------------------------------
export default logger;
