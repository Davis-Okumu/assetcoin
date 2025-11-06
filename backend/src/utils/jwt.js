// src/utils/jwt.js

import jwt from 'jsonwebtoken';
import { config } from '../config/env.js'; // ensure JWT_SECRET and JWT_EXPIRY are in your env

/**
 * Generate a JWT token for a user
 * @param {Object} payload - data to encode in the token (e.g., userId, role)
 * @param {string} [expiresIn=config.JWT_EXPIRY] - token expiry (e.g., '1h', '7d')
 * @returns {string} - signed JWT token
 */
export const generateToken = (payload, expiresIn = config.JWT_EXPIRY) => {
  if (!payload) throw new Error("Payload is required to generate token");
  return jwt.sign(payload, config.JWT_SECRET, { expiresIn });
};

/**
 * Verify a JWT token and return decoded data
 * @param {string} token - JWT token from client
 * @returns {Object} - decoded token payload
 * @throws {Error} - if token is invalid or expired
 */
export const verifyToken = (token) => {
  if (!token) throw new Error("Token is required for verification");
  return jwt.verify(token, config.JWT_SECRET);
};

/**
 * Decode a JWT token without verifying (useful for non-sensitive data)
 * @param {string} token - JWT token
 * @returns {Object|null} - decoded payload or null if invalid
 */
export const decodeToken = (token) => {
  try {
    return jwt.decode(token);
  } catch (err) {
    return null;
  }
};

/**
 * Middleware to protect routes requiring authentication
 * Adds `req.user` with decoded token payload
 */
export const authenticateJWT = (req, res, next) => {
  const authHeader = req.headers.authorization || req.headers.Authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ message: 'Access token missing or malformed' });
  }

  const token = authHeader.split(' ')[1];
  try {
    const decoded = verifyToken(token);
    req.user = decoded; // attach user info to request
    next();
  } catch (err) {
    return res.status(403).json({ message: 'Invalid or expired token' });
  }
};
