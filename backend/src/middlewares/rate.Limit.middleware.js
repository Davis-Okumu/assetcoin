// src/middlewares/rateLimit.middleware.js

import rateLimit from "express-rate-limit";

/**
 * Global base rate limit (general API protection)
 * Recommended: 100 requests / 15 minutes
 */
export const apiRateLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: "Too many requests. Please slow down.",
  },
});

/**
 * Strict limit for login, signup, forgot password, OTP verification
 * Prevents brute force attacks and OTP spamming
 */
export const authRateLimiter = rateLimit({
  windowMs: 10 * 60 * 1000, // 10 minutes
  max: 5, // Allow max 5 attempts in 10 minutes
  message: {
    success: false,
    message:
      "Too many attempts. Please wait 10 minutes before trying again.",
  },
});

/**
 * Asset Upload / Tokenization submission limit
 * Prevents bots or malicious actors mass-submitting assets
 */
export const assetUploadRateLimiter = rateLimit({
  windowMs: 30 * 60 * 1000, // 30 minutes
  max: 3, // User allowed 3 uploads/edits every 30 min
  message: {
    success: false,
    message: "Too many asset submissions. Please try again later.",
  },
});

/**
 * Marketplace & wallet transaction rate limit
 * Prevents token price manipulation & wallet flooding
 */
export const transactionRateLimiter = rateLimit({
  windowMs: 5 * 60 * 1000, // 5 minutes
  max: 10,
  message: {
    success: false,
    message: "Transaction rate limit reached. Please slow down.",
  },
});
