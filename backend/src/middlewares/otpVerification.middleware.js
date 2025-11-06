// src/middlewares/otpVerification.middleware.js

import userRepo from "../repositories/user.repo.js";

/**
 * Middleware to ensure user has completed OTP verification.
 * Used on: Wallet, Assets, Trading, Portfolio, Payments, Withdrawals
 */
const requireOTPVerification = async (req, res, next) => {
  try {
    const user = req.user; // already set by authenticateUser middleware

    if (!user) {
      return res.status(401).json({
        success: false,
        message: "Authentication required. Please log in.",
      });
    }

    if (!user.isVerified) {
      return res.status(403).json({
        success: false,
        message: "Your account is not verified. Please complete OTP verification.",
        redirectTo: "/verify-otp" // for mobile navigation logic
      });
    }

    next();
  } catch (error) {
    next(error);
  }
};

/**
 * Middleware to rate-limit OTP resends
 * Prevent users from requesting OTP repeatedly (spam / cost control)
 */
const limitOTPResend = async (req, res, next) => {
  try {
    const user = req.user;

    if (!user) {
      return res.status(401).json({
        success: false,
        message: "Authentication required to resend OTP.",
      });
    }

    const now = Date.now();
    const lastSent = user.lastOTPSentAt ? new Date(user.lastOTPSentAt).getTime() : 0;

    // Enforce a minimum 60-second resend interval
    if (now - lastSent < 60 * 1000) {
      const timeLeft = Math.ceil((60 * 1000 - (now - lastSent)) / 1000);
      return res.status(429).json({
        success: false,
        message: `Please wait ${timeLeft}s before requesting a new OTP.`,
      });
    }

    next();
  } catch (error) {
    next(error);
  }
};

// Default export as an object containing both middlewares
export default {
  requireOTPVerification,
  limitOTPResend,
};
