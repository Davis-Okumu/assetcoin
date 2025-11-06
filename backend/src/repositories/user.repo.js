// src/repositories/user.repo.js
import User from "../models/user.model.js";
import { Op } from "sequelize";

class UserRepo {
  static async create(data) {
    return User.create(data);
  }

  static async findById(id) {
    return User.findByPk(id);
  }

  static async findByPhone(phone) {
    return User.findOne({ where: { phone } });
  }

  // Find by email or phone (for login + registration checks)
  static async findByEmailOrPhone(email, phone) {
    return User.findOne({
      where: {
        [Op.or]: [{ email }, { phone }]
      }
    });
  }

  static async update(id, data) {
    return User.update(data, { where: { id } });
  }

  static async delete(id) {
    return User.destroy({ where: { id } });
  }

  /**
   * Store OTP and expiry for a user
   */
  static async storeOtp(userId, otp, expiresAt) {
    return User.update(
      { otp, otpExpiresAt: expiresAt },
      { where: { id: userId } }
    );
  }

  /**
   * Verify OTP and clear after successful match
   */
  static async verifyOtp(userId, otp) {
    const user = await User.findByPk(userId);

    if (!user || !user.otp || !user.otpExpiresAt) return false;

    const now = new Date();
    const expiresAt = new Date(user.otpExpiresAt);

    if (now > expiresAt) return false; // OTP expired
    if (user.otp !== otp) return false; // OTP mismatch

    // Clear OTP once verified
    await User.update(
      { otp: null, otpExpiresAt: null },
      { where: { id: userId } }
    );

    return true;
  }

  /**
   * Update password
   */
  static async updatePassword(userId, newPassword) {
    return User.update(
      { password: newPassword },
      { where: { id: userId } }
    );
  }

  /**
   * Update KYC status
   */
  static async updateKycStatus(userId, status) {
    return User.update(
      { kycVerified: status },
      { where: { id: userId } }
    );
  }
}

export default UserRepo;
