// src/utils/logger.js
import fs from 'fs';
import path from 'path';

/**
 * Logger class for structured logging
 */
class Logger {
  constructor() {
    this.logDir = path.join(process.cwd(), 'logs');

    // Create logs directory if it doesn't exist
    if (!fs.existsSync(this.logDir)) {
      fs.mkdirSync(this.logDir);
    }

    this.logFile = path.join(this.logDir, 'app.log');
  }

  /**
   * Write log entry to file
   * @param {string} level - 'INFO' | 'ERROR' | 'WARN' | 'DEBUG'
   * @param {string} message - Message to log
   */
  writeLog(level, message) {
    const timestamp = new Date().toISOString();
    const logEntry = `[${timestamp}] [${level}] ${message}\n`;
    fs.appendFileSync(this.logFile, logEntry, { encoding: 'utf8' });

    // Also print to console
    switch (level) {
      case 'ERROR':
        console.error(logEntry);
        break;
      case 'WARN':
        console.warn(logEntry);
        break;
      case 'DEBUG':
        console.debug(logEntry);
        break;
      default:
        console.log(logEntry);
    }
  }

  info(message) {
    this.writeLog('INFO', message);
  }

  error(message) {
    this.writeLog('ERROR', message);
  }

  warn(message) {
    this.writeLog('WARN', message);
  }

  debug(message) {
    this.writeLog('DEBUG', message);
  }
}

// Export a single instance for global use
export const logger = new Logger();
