// src/utils/otp.js

import crypto from 'crypto';
import  UserRepo from "../repositories/user.repo.js"; // ensure this path is correct

/**
 * Generate a numeric OTP
 * @param {number} length - number of digits for the OTP (default 6)
 * @returns {string} - generated OTP
 */
export const generateOTP = (length = 6) => {
  if (length < 4) length = 4; // minimum length for security
  const otp = crypto.randomInt(0, Math.pow(10, length)).toString().padStart(length, '0');
  return otp;
};

/**
 * Generate an OTP object with expiry for storage
 * @param {number} expireMinutes - minutes until OTP expires (default 5)
 * @param {number} length - number of digits for OTP (default 6)
 * @returns {Object} - { otp, expiresAt }
 */
export const createOTP = (expireMinutes = 5, length = 6) => {
  const otp = generateOTP(length);
  const expiresAt = new Date(Date.now() + expireMinutes * 60 * 1000); // expiry in ms
  return { otp, expiresAt };
};

/**
 * Verify a provided OTP against a stored OTP object
 * @param {string} userOTP - OTP input by the user
 * @param {Object} storedOTP - { otp: string, expiresAt: Date }
 * @returns {boolean} - true if OTP is valid and not expired
 */
export const verifyOTP = (userOTP, storedOTP) => {
  if (!storedOTP || !storedOTP.otp || !storedOTP.expiresAt) return false;
  const now = new Date();
  if (now > new Date(storedOTP.expiresAt)) return false; // expired
  return userOTP === storedOTP.otp;
};

/**
 * Optional: Helper to mask OTP when sending logs (for security)
 * e.g., show only last 2 digits
 * @param {string} otp
 * @returns {string}
 */
export const maskOTP = (otp) => {
  if (!otp || otp.length < 2) return '****';
  const masked = '*'.repeat(otp.length - 2) + otp.slice(-2);
  return masked;
};

/**
 * Send OTP to a user and store it for later verification
 * @param {Object} user - user object (must contain id, email or phone)
 * @param {number} expireMinutes - expiry time in minutes (default 5)
 * @returns {Object} - { otp, expiresAt }
 */
export const sendOtp = async (user, expireMinutes = 5) => {
  const { otp, expiresAt } = createOTP(expireMinutes);

  // store OTP in DB via repository
  await userRepo.storeOtp(user.id, otp, expiresAt);

  // temporarily log OTP (replace with SMS/Email provider later)
  console.log(`📨 OTP for ${user.phone || user.email}: ${maskOTP(otp)} (real: ${otp})`);

  return { otp, expiresAt };
};
