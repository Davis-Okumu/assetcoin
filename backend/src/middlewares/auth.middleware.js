// src/middlewares/auth.middleware.js

import jwt from "jsonwebtoken";
import config from "../config/env.js";
import userRepo from "../repositories/user.repo.js";

/**
 * Authentication & Authorization middlewares
 * - Authenticate request using JWT
 * - Ensure verified user for sensitive actions
 * - Enforce role-based access control
 */
const AuthMiddleware = {
  /**
   * Authenticate request using JWT
   * - Required for all logged-in pages (wallet, profile, assets, trading, etc.)
   */
  authenticateUser: async (req, res, next) => {
    try {
      const authHeader = req.headers.authorization;

      if (!authHeader || !authHeader.startsWith("Bearer ")) {
        return res.status(401).json({
          success: false,
          message: "Authentication required. Please log in.",
        });
      }

      const token = authHeader.split(" ")[1];
      const decoded = jwt.verify(token, config.JWT_SECRET);

      const user = await userRepo.findById(decoded.id);
      if (!user) {
        return res.status(401).json({
          success: false,
          message: "User no longer exists. Please log in again.",
        });
      }

      req.user = user; // attach user to request for next handlers
      next();
    } catch (error) {
      return res.status(401).json({
        success: false,
        message: "Invalid or expired token.",
      });
    }
  },

  /**
   * Ensure phone and email verification before sensitive features
   * Used in: trading, deposits, withdrawals, uploading real assets, etc.
   */
  requireVerifiedUser: (req, res, next) => {
    if (!req.user.isVerified) {
      return res.status(403).json({
        success: false,
        message:
          "Your account is not verified. Please complete OTP verification first.",
      });
    }
    next();
  },

  /**
   * Enforce role-based access control
   * Example usage: requireRole('admin')
   */
  requireRole: (...allowedRoles) => {
    return (req, res, next) => {
      if (!allowedRoles.includes(req.user.role)) {
        return res.status(403).json({
          success: false,
          message: "You do not have permission to access this resource.",
        });
      }
      next();
    };
  },
};

export default AuthMiddleware;
