// src/utils/hash.js
import crypto from 'crypto';
import bcrypt from 'bcrypt';

// -------------------- Password Hashing --------------------
const SALT_ROUNDS = 12;

/**
 * Hash a plaintext password
 * @param {string} password
 * @returns {Promise<string>} hashed password
 */
export const hashPassword = async (password) => {
  return await bcrypt.hash(password, SALT_ROUNDS);
};

/**
 * Compare plaintext password against hashed password
 * @param {string} password
 * @param {string} hashedPassword
 * @returns {Promise<boolean>}
 */
export const comparePassword = async (password, hashedPassword) => {
  return await bcrypt.compare(password, hashedPassword);
};

// -------------------- SHA256 Hashing --------------------
/**
 * Generate a SHA256 hash of a string
 * @param {string} data
 * @returns {string}
 */
export const sha256 = (data) => {
  return crypto.createHash('sha256').update(data).digest('hex');
};

// -------------------- Digital Signatures --------------------
/**
 * Generate a HMAC signature for a payload
 * @param {string} payload
 * @param {string} secret
 * @returns {string} signature
 */
export const generateHMAC = (payload, secret) => {
  return crypto.createHmac('sha256', secret).update(payload).digest('hex');
};

/**
 * Verify a HMAC signature
 * @param {string} payload
 * @param {string} secret
 * @param {string} signature
 * @returns {boolean}
 */
export const verifyHMAC = (payload, secret, signature) => {
  const hash = generateHMAC(payload, secret);
  return hash === signature;
};

// -------------------- Blockchain/Asset Ledger Utility --------------------
/**
 * Create a simple hash chain for blockchain-like entries
 * @param {string} previousHash
 * @param {Object} data
 * @returns {string} new hash
 */
export const createBlockHash = (previousHash, data) => {
  const dataString = JSON.stringify(data) + previousHash;
  return sha256(dataString);
};
