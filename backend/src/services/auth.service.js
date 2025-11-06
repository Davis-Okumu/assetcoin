// src/services/auth.service.js

import UserRepo from "../repositories/user.repo.js";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import config from "../config/env.js";
import { sendOtp } from "../utils/otp.js";

export default class AuthService {
  /**
   * Register a new user (Sign Up)
   * Includes KYC via National ID and OTP verification
   * @param {Object} userData - firstName, lastName, nationalId, phone, email, password
   * @returns {Object} user
   */
  static async registerUser(userData) {
    const { email, phone, password, nationalId } = userData;

    // Check for existing user by email or phone
    const existingUser = await UserRepo.findByEmailOrPhone(email, phone);
    if (existingUser) {
      throw new Error("User already exists with this email or phone number");
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Create user record
    const newUser = await UserRepo.create({
      ...userData,
      password: hashedPassword,
      kycVerified: false, // pending verification
    });

    // Send OTP for verification (email or phone)
    await sendOtp(newUser);

    return newUser;
  }

  /**
   * Verify OTP for user registration or sensitive actions
   * @param {string} userId
   * @param {string} otp
   */
  static async verifyOtp(userId, otp) {
    const isValid = await UserRepo.verifyOtp(userId, otp);
    if (!isValid) throw new Error("Invalid or expired OTP");

    // Mark KYC as verified if this is registration verification
    await UserRepo.updateKycStatus(userId, true);

    return { message: "OTP verified successfully" };
  }

  /**
   * Authenticate user (Login)
   * @param {string} identifier - email or phone
   * @param {string} password
   * @returns {Object} token + user
   */
  static async login(identifier, password) {
    const user = await UserRepo.findByEmailOrPhone(identifier, identifier);
    if (!user) throw new Error("Invalid login credentials");

    const passwordMatch = await bcrypt.compare(password, user.password);
    if (!passwordMatch) throw new Error("Invalid login credentials");

    // Generate JWT token
    const token = jwt.sign(
      { id: user.id, email: user.email },
      config.JWT_SECRET,
      { expiresIn: config.JWT_EXPIRY }
    );

    return { user, token };
  }

  /**
   * Biometric login placeholder (fingerprint/face ID)
   * Could integrate with device SDKs / external auth provider
   */
  static async biometricLogin(userId) {
    const user = await UserRepo.findById(userId);
    if (!user) throw new Error("User not found");

    const token = jwt.sign(
      { id: user.id, email: user.email },
      config.JWT_SECRET,
      { expiresIn: config.JWT_EXPIRY }
    );

    return { user, token };
  }

  /**
   * Reset password request (sends OTP)
   * @param {string} emailOrPhone
   */
  static async requestPasswordReset(emailOrPhone) {
    const user = await UserRepo.findByEmailOrPhone(emailOrPhone, emailOrPhone);
    if (!user) throw new Error("User not found");

    await sendOtp(user, "password-reset");
    return { message: "OTP sent for password reset" };
  }

  /**
   * Reset password after OTP verification
   * @param {string} userId
   * @param {string} otp
   * @param {string} newPassword
   */
  static async resetPassword(userId, otp, newPassword) {
    const isValid = await UserRepo.verifyOtp(userId, otp);
    if (!isValid) throw new Error("Invalid or expired OTP");

    const hashedPassword = await bcrypt.hash(newPassword, 10);
    await UserRepo.updatePassword(userId, hashedPassword);

    return { message: "Password reset successfully" };
  }

  /**
   * Refresh JWT token
   * @param {string} token
   */
  static async refreshToken(token) {
    try {
      const payload = jwt.verify(token, config.JWT_SECRET);
      const newToken = jwt.sign(
        { id: payload.id, email: payload.email },
        config.JWT_SECRET,
        { expiresIn: config.JWT_EXPIRY }
      );
      return { token: newToken };
    } catch (err) {
      throw new Error("Invalid or expired token");
    }
  }
}
