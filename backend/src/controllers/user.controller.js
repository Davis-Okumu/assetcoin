// src/controllers/user.controller.js
import UserService from "../services/user.service.js";

class UserController {
  // -------------------------------
  // 1. User Registration / Sign Up
  // -------------------------------
  static async register(req, res) {
    try {
      const userData = req.body;
      const user = await UserService.registerUser(userData);

      // TODO: Trigger OTP email/SMS here using external service (SendGrid/Twilio)
      // Example: await NotificationService.sendOtp(user.phone, otp);

      return res.status(201).json({
        success: true,
        message: "User registered successfully. Please verify OTP.",
        data: user,
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 2. User Login / Authentication
  // -------------------------------
  static async login(req, res) {
    try {
      const { identifier, password } = req.body; // phone or email
      const { user, token } = await UserService.authenticateUser(identifier, password);

      return res.status(200).json({
        success: true,
        message: "Login successful",
        data: { user, token },
      });
    } catch (err) {
      return res.status(401).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 3. Fetch User Profile
  // -------------------------------
  static async getProfile(req, res) {
    try {
      const userId = req.user.id; // Get from authenticated user
      const user = await UserService.getUserProfile(userId);
      return res.status(200).json({ success: true, data: user });
    } catch (err) {
      return res.status(404).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 4. Update User Profile
  // -------------------------------
  static async updateProfile(req, res) {
    try {
      const userId = req.user.id; // Get from authenticated user
      const updateData = req.body;
      const updatedUser = await UserService.updateUserProfile(userId, updateData);
      return res.status(200).json({ success: true, data: updatedUser });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 4b. Update Profile Photo
  // -------------------------------
  static async updateProfilePhoto(req, res) {
    try {
      const userId = req.user.id;
      const { photoUrl } = req.body; // Or handle file upload
      const updatedUser = await UserService.updateUserProfile(userId, { profilePhoto: photoUrl });
      return res.status(200).json({ 
        success: true, 
        message: "Profile photo updated successfully",
        data: updatedUser 
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 5. Change Password
  // -------------------------------
  static async changePassword(req, res) {
    try {
      const userId = req.user.id; // Get from authenticated user
      const { oldPassword, newPassword } = req.body;
      await UserService.changePassword(userId, oldPassword, newPassword);
      return res.status(200).json({ success: true, message: "Password changed successfully" });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 6. Download User Data (GDPR)
  // -------------------------------
  static async downloadUserData(req, res) {
    try {
      const userId = req.user.id;
      const userData = await UserService.exportUserData(userId);
      
      res.setHeader('Content-Type', 'application/json');
      res.setHeader('Content-Disposition', `attachment; filename="user-data-${userId}.json"`);
      
      return res.status(200).json({
        success: true,
        message: "User data exported successfully",
        data: userData
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 7. Deactivate / Delete Account
  // -------------------------------
  static async deactivateAccount(req, res) {
    try {
      const userId = req.user.id; // Get from authenticated user
      await UserService.deactivateAccount(userId);
      return res.status(200).json({ success: true, message: "Account deactivated" });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  static async deleteAccount(req, res) {
    try {
      const userId = req.user.id; // Get from authenticated user
      await UserService.deleteAccount(userId);
      return res.status(200).json({ success: true, message: "Account deleted permanently" });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 8. Notifications Management
  // -------------------------------
  static async getNotifications(req, res) {
    try {
      const userId = req.user.id;
      const { status, category, page = 1, limit = 20 } = req.query;
      
      const notifications = await UserService.getNotifications(userId, {
        status,
        category,
        page: parseInt(page),
        limit: parseInt(limit)
      });
      
      return res.status(200).json({ 
        success: true, 
        data: notifications 
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  static async markNotificationsRead(req, res) {
    try {
      const userId = req.user.id;
      const { notificationIds } = req.body; // Array of notification IDs
      
      await UserService.markNotificationsAsRead(userId, notificationIds);
      
      return res.status(200).json({ 
        success: true, 
        message: "Notifications marked as read" 
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  static async updateNotificationPreferences(req, res) {
    try {
      const userId = req.user.id;
      const preferences = req.body; // { email: true, sms: false, inApp: true }
      
      const updated = await UserService.updateNotificationPreferences(userId, preferences);
      
      return res.status(200).json({ 
        success: true, 
        message: "Notification preferences updated",
        data: updated
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 9. Wallet & Transactions
  // -------------------------------
  static async getWalletSummary(req, res) {
    try {
      const userId = req.user.id;
      const walletData = await UserService.getWalletSummary(userId);
      
      return res.status(200).json({ 
        success: true, 
        data: walletData 
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  static async getTransactionHistory(req, res) {
    try {
      const userId = req.user.id;
      const { page = 1, limit = 20, type, status } = req.query;
      
      const transactions = await UserService.getTransactionHistory(userId, {
        page: parseInt(page),
        limit: parseInt(limit),
        type,
        status
      });
      
      return res.status(200).json({ 
        success: true, 
        data: transactions 
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 10. Generate Password Reset / OTP
  // -------------------------------
  static async generatePasswordReset(req, res) {
    try {
      const userId = req.params.id;
      const token = await UserService.generatePasswordResetToken(userId);

      // TODO: Send token via email/SMS using chosen free service
      return res.status(200).json({
        success: true,
        message: "Password reset token generated",
        data: { token },
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 11. KYC Status / Verification
  // -------------------------------
  static async getKycStatus(req, res) {
    try {
      const userId = req.params.id;
      const status = await UserService.getKycStatus(userId);
      return res.status(200).json({ success: true, data: { kycStatus: status } });
    } catch (err) {
      return res.status(404).json({ success: false, message: err.message });
    }
  }

  static async updateKycStatus(req, res) {
    try {
      const userId = req.params.id;
      const { status, remarks } = req.body;
      const updatedUser = await UserService.updateKycStatus(userId, status, remarks);
      return res.status(200).json({ success: true, data: updatedUser });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 12. Fetch Dashboard Data
  // -------------------------------
  static async getDashboard(req, res) {
    try {
      const userId = req.user.id; // Get from authenticated user
      const dashboardData = await UserService.getDashboard(userId);
      return res.status(200).json({ success: true, data: dashboardData });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }
}

export default UserController;