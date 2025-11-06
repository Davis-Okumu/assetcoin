// src/utils/password.js

import bcrypt from 'bcrypt';

/**
 * Hash a plain text password
 * @param {string} plainPassword - The plain text password
 * @returns {Promise<string>} - Returns the hashed password
 */
export const hashPassword = async (plainPassword) => {
  if (!plainPassword) throw new Error("Password is required for hashing");
  const saltRounds = 12; // strong enough for security and performance
  return await bcrypt.hash(plainPassword, saltRounds);
};

/**
 * Compare a plain password with a hashed password
 * @param {string} plainPassword - The plain text password
 * @param {string} hashedPassword - The hashed password stored in DB
 * @returns {Promise<boolean>} - Returns true if passwords match
 */
export const comparePassword = async (plainPassword, hashedPassword) => {
  if (!plainPassword || !hashedPassword) throw new Error("Both passwords are required for comparison");
  return await bcrypt.compare(plainPassword, hashedPassword);
};

/**
 * Validate password strength
 * Requirements: min 8 chars, at least 1 uppercase, 1 lowercase, 1 number, 1 special char
 * @param {string} password 
 * @returns {boolean} - Returns true if password is strong enough
 */
export const isStrongPassword = (password) => {
  if (!password) return false;
  const strongPasswordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).{8,}$/;
  return strongPasswordRegex.test(password);
};

/**
 * Generate a random temporary password (useful for OTP fallback or admin resets)
 * @param {number} length 
 * @returns {string}
 */
export const generateTempPassword = (length = 12) => {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*()_+';
  let tempPassword = '';
  for (let i = 0; i < length; i++) {
    tempPassword += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return tempPassword;
};
