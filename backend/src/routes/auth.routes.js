// src/routes/auth.routes.js

import { Router } from "express";
import AuthController from "../controllers/auth.controller.js";
import otpVerificationMiddleware from "../middlewares/otpVerification.middleware.js";

const router = Router();

/**
 * AUTH ROUTES
 * Handles:
 * - Account Registration
 * - Login
 * - OTP Verification for account activation
 * - Password reset via OTP
 */

/**
 * @route POST /auth/signup
 * User signs up → OTP is generated & sent via email/SMS
 */
router.post("/signup", (req, res, next) => AuthController.register(req, res, next));

/**
 * @route POST /auth/login
 * User logs in using email/phone & password → returns JWT
 */
router.post("/login", (req, res, next) => AuthController.login(req, res, next));

/**
 * @route POST /auth/verify-otp
 * Confirms account creation or password reset, depending on type
 */
router.post(
  "/verify-otp",
  (req, res, next) => AuthController.verifyOtp(req, res, next)
);

/**
 * @route POST /auth/resend-otp
 * Resends OTP code (useful if user didn't receive initial one)
 */
router.post("/resend-otp", (req, res, next) => AuthController.resendOtp(req, res, next));

/**
 * @route POST /auth/forgot-password
 * Begins reset flow → sends OTP to email/phone
 */
router.post("/forgot-password", (req, res, next) => AuthController.forgotPassword(req, res, next));

/**
 * @route POST /auth/reset-password
 * Completes reset after OTP verification
 */
router.post(
  "/reset-password",
  (req, res, next) => AuthController.resetPassword(req, res, next)
);

export default router;