// src/services/user.service.js
import UserRepo from "../repositories/user.repo.js";
import KycLogRepo from "../repositories/kyc_logs.repo.js";
import WalletRepo from "../repositories/wallet.repo.js";
import TransactionRepo from "../repositories/transaction.repo.js"; // Add this import
import NotificationRepo from "../repositories/notification.repo.js"; // Add this import
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import config from "../config/env.js";
import crypto from "crypto";
import sendSms from "../utils/sms.js"; // Africa's Talking wrapper
import { sendEmail } from "../utils/email.js"; // SendGrid wrapper

class UserService {
  // -------------------------------
  // 1. Register / Sign Up User
  // -------------------------------
  static async registerUser(userData) {
    const { firstName, lastName, phone, email, nationalId, password } = userData;

    const existingUser = await UserRepo.findByPhone(phone);
    if (existingUser) throw new Error("Phone number already registered");

    const passwordHash = await bcrypt.hash(password, 10);

    const user = await UserRepo.create({
      firstName,
      lastName,
      phone,
      email,
      nationalId,
      passwordHash,
      role: "user",
      kycStatus: "pending",
    });

    await WalletRepo.create({ userId: user.id, fiatBalance: 0 });
    await KycLogRepo.create({ userId: user.id });

    // Generate OTP
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    user.otp = otp;

    if (phone) await sendSms(phone, `Your verification OTP is: ${otp}`);
    if (email) await sendEmail(email, "OTP Verification", `Your verification OTP is: ${otp}`);

    return user;
  }

  // -------------------------------
  // 2. Authenticate User (Login)
  // -------------------------------
  static async authenticateUser(identifier, password) {
    let user;
    if (identifier.includes("@")) {
      const users = await UserRepo.findAll({ email: identifier });
      user = users[0] || null;
    } else {
      user = await UserRepo.findByPhone(identifier);
    }

    if (!user) throw new Error("User not found");

    const isMatch = await bcrypt.compare(password, user.passwordHash);
    if (!isMatch) throw new Error("Invalid password");

    const token = jwt.sign(
      { id: user.id, phone: user.phone, role: user.role },
      config.JWT_SECRET,
      { expiresIn: config.JWT_EXPIRY }
    );

    return { user, token };
  }

  // -------------------------------
  // 3. Generate OTP for password reset
  // -------------------------------
  static async generatePasswordResetOtp(phoneOrEmail) {
    let user;
    if (phoneOrEmail.includes("@")) {
      const users = await UserRepo.findAll({ email: phoneOrEmail });
      user = users[0] || null;
    } else {
      user = await UserRepo.findByPhone(phoneOrEmail);
    }
    if (!user) throw new Error("User not found");

    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    user.otp = otp;

    if (user.phone) await sendSms(user.phone, `Your password reset OTP is: ${otp}`);
    if (user.email) await sendEmail(user.email, "Password Reset OTP", `Your OTP code is: ${otp}`);

    return { message: "OTP sent successfully." };
  }

  // -------------------------------
  // 4. Reset Password after OTP verification
  // -------------------------------
  static async resetPassword(userId, otp, newPassword) {
    const user = await UserRepo.findById(userId);
    if (!user) throw new Error("User not found");
    if (user.otp !== otp) throw new Error("Invalid OTP");

    user.passwordHash = await bcrypt.hash(newPassword, 10);
    user.otp = null;
    await UserRepo.update(userId, { passwordHash: user.passwordHash, otp: null });

    return { message: "Password reset successfully." };
  }

  // -------------------------------
  // 5. Fetch / Update Profile
  // -------------------------------
  static async getUserProfile(userId) {
    const user = await UserRepo.findById(userId);
    if (!user) throw new Error("User not found");
    return user;
  }

  static async updateUserProfile(userId, updateData) {
    await UserRepo.update(userId, updateData);
    return await UserRepo.findById(userId);
  }

  // -------------------------------
  // 6. Export User Data (GDPR Compliance)
  // -------------------------------
  static async exportUserData(userId) {
    const user = await UserRepo.findById(userId);
    if (!user) throw new Error("User not found");

    const wallet = await WalletRepo.findByUser(userId);
    const kycLogs = await KycLogRepo.findByUser(userId);
    
    // Get transactions if repo exists
    let transactions = [];
    try {
      transactions = await TransactionRepo.findByUser(userId);
    } catch (err) {
      console.log("Transaction history not available");
    }

    // Get notifications if repo exists
    let notifications = [];
    try {
      notifications = await NotificationRepo.findByUser(userId);
    } catch (err) {
      console.log("Notifications not available");
    }

    // Remove sensitive data
    const { passwordHash, otp, ...safeUserData } = user;

    return {
      user: safeUserData,
      wallet,
      kycLogs,
      transactions,
      notifications,
      exportedAt: new Date().toISOString(),
    };
  }

  // -------------------------------
  // 7. Change Password
  // -------------------------------
  static async changePassword(userId, oldPassword, newPassword) {
    const user = await UserRepo.findById(userId);
    if (!user) throw new Error("User not found");

    const isMatch = await bcrypt.compare(oldPassword, user.passwordHash);
    if (!isMatch) throw new Error("Old password is incorrect");

    const passwordHash = await bcrypt.hash(newPassword, 10);
    await UserRepo.update(userId, { passwordHash });

    return true;
  }

  // -------------------------------
  // 8. Deactivate / Delete Account
  // -------------------------------
  static async deactivateAccount(userId) {
    await UserRepo.update(userId, { role: "deactivated" });
    return true;
  }

  static async deleteAccount(userId) {
    await UserRepo.delete(userId);
    return true;
  }

  // -------------------------------
  // 9. Notifications Management
  // -------------------------------
  static async getNotifications(userId, options = {}) {
    const { status, category, page = 1, limit = 20 } = options;

    try {
      // Build filter criteria
      const filters = { userId };
      if (status) filters.status = status;
      if (category) filters.category = category;

      // Get notifications with pagination
      const notifications = await NotificationRepo.findAll(filters, {
        limit,
        offset: (page - 1) * limit,
        orderBy: 'createdAt',
        order: 'DESC'
      });

      const total = await NotificationRepo.count(filters);

      return {
        notifications,
        pagination: {
          page,
          limit,
          total,
          totalPages: Math.ceil(total / limit),
        },
      };
    } catch (err) {
      console.error("Error fetching notifications:", err);
      // Return empty if notification system not yet implemented
      return {
        notifications: [],
        pagination: { page: 1, limit: 20, total: 0, totalPages: 0 },
      };
    }
  }

  static async markNotificationsAsRead(userId, notificationIds) {
    try {
      if (!Array.isArray(notificationIds) || notificationIds.length === 0) {
        throw new Error("Invalid notification IDs");
      }

      // Mark each notification as read
      for (const notificationId of notificationIds) {
        await NotificationRepo.update(notificationId, { 
          status: "read",
          readAt: new Date() 
        });
      }

      return true;
    } catch (err) {
      console.error("Error marking notifications as read:", err);
      throw new Error("Failed to update notifications");
    }
  }

  static async updateNotificationPreferences(userId, preferences) {
    const { email, sms, inApp } = preferences;

    const updateData = {
      notificationPreferences: {
        email: email !== undefined ? email : true,
        sms: sms !== undefined ? sms : true,
        inApp: inApp !== undefined ? inApp : true,
      },
    };

    await UserRepo.update(userId, updateData);
    return await UserRepo.findById(userId);
  }

  // -------------------------------
  // 10. Wallet & Transaction Management
  // -------------------------------
  static async getWalletSummary(userId) {
    try {
      const wallet = await WalletRepo.findByUser(userId);
      if (!wallet) {
        // Create wallet if it doesn't exist
        return await WalletRepo.create({ userId, fiatBalance: 0 });
      }

      // Get recent transactions count
      let recentTransactionsCount = 0;
      try {
        const recentTransactions = await TransactionRepo.findByUser(userId, {
          limit: 5,
          orderBy: 'createdAt',
          order: 'DESC'
        });
        recentTransactionsCount = recentTransactions.length;
      } catch (err) {
        console.log("Recent transactions not available");
      }

      return {
        ...wallet,
        recentTransactionsCount,
      };
    } catch (err) {
      console.error("Error fetching wallet summary:", err);
      throw new Error("Failed to fetch wallet summary");
    }
  }

  static async getTransactionHistory(userId, options = {}) {
    const { page = 1, limit = 20, type, status } = options;

    try {
      // Build filter criteria
      const filters = { userId };
      if (type) filters.type = type;
      if (status) filters.status = status;

      // Get transactions with pagination
      const transactions = await TransactionRepo.findAll(filters, {
        limit,
        offset: (page - 1) * limit,
        orderBy: 'createdAt',
        order: 'DESC'
      });

      const total = await TransactionRepo.count(filters);

      return {
        transactions,
        pagination: {
          page,
          limit,
          total,
          totalPages: Math.ceil(total / limit),
        },
      };
    } catch (err) {
      console.error("Error fetching transaction history:", err);
      // Return empty if transaction system not yet implemented
      return {
        transactions: [],
        pagination: { page: 1, limit: 20, total: 0, totalPages: 0 },
      };
    }
  }

  // -------------------------------
  // 11. KYC Status / Verification
  // -------------------------------
  static async getKycStatus(userId) {
    const user = await UserRepo.findById(userId);
    return user.kycStatus;
  }

  static async updateKycStatus(userId, status, remarks = null) {
    if (!["pending", "verified", "rejected"].includes(status)) throw new Error("Invalid KYC status");

    await UserRepo.update(userId, { kycStatus: status });

    const logs = await KycLogRepo.findByUser(userId);
    if (logs.length > 0) {
      const latestLog = logs[logs.length - 1];
      await KycLogRepo.update(latestLog.id, {
        status,
        remarks,
        verifiedAt: status === "verified" ? new Date() : null,
      });
    }

    return await UserRepo.findById(userId);
  }

  // -------------------------------
  // 12. Dashboard Data
  // -------------------------------
  static async getDashboard(userId) {
    const user = await UserRepo.findById(userId);
    const wallet = await WalletRepo.findByUser(userId);
    
    // Get recent notifications
    let notifications = [];
    try {
      const notificationData = await this.getNotifications(userId, { limit: 5 });
      notifications = notificationData.notifications;
    } catch (err) {
      console.log("Notifications not available");
    }

    // Get recent transactions
    let transactions = [];
    try {
      const transactionData = await this.getTransactionHistory(userId, { limit: 5 });
      transactions = transactionData.transactions;
    } catch (err) {
      console.log("Transactions not available");
    }

    return {
      user,
      wallet,
      notifications,
      recentTransactions: transactions,
      assets: [], // can fetch via AssetService
    };
  }
}

export default UserService;