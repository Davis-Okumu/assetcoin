import authService from "../services/auth.service.js";
import kycService from "../services/kyc.service.js";
import notificationService from "../services/notification.service.js";

const AuthController = {
  /**
   * User Registration (Sign Up)
   * Creates account → Sends OTP to phone/email → Requires verification
   */
  register: async (req, res, next) => {
    try {
      const {
        firstName,
        lastName,
        nationalId,
        phoneNumber,
        email,
        password,
        confirmPassword,
      } = req.body;

      const user = await authService.register({
        firstName,
        lastName,
        nationalId,
        phoneNumber,
        email,
        password,
        confirmPassword,
      });

      // Send OTP for identity confirmation
      await authService.sendVerificationOtp(user.id, "phone");
      await authService.sendVerificationOtp(user.id, "email");

      // Log notification
      await notificationService.create(user.id, {
        title: "Welcome to Asset-Backed Token Exchange",
        message: "Verify your account to unlock full features.",
        category: "System",
      });

      res.status(201).json({
        success: true,
        message: "Account created successfully. OTP sent to phone and email.",
        data: { userId: user.id },
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Verify OTP (Account Activation)
   */
  verifyOtp: async (req, res, next) => {
    try {
      const { userId, otp, type } = req.body; // type = email or phone
      await authService.verifyOtp(userId, otp, type);

      res.status(200).json({
        success: true,
        message: `${type.toUpperCase()} verification successful.`,
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Resend OTP (Account Activation)
   */
  resendOtp: async (req, res, next) => {
    try {
      const { userId, type } = req.body; // type = 'phone' or 'email'
      await authService.sendVerificationOtp(userId, type);

      res.status(200).json({
        success: true,
        message: `OTP resent to ${type} successfully.`,
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Login (Phone/Email + Password)
   */
  login: async (req, res, next) => {
    try {
      const { identifier, password } = req.body; // identifier = email or phone
      const loginData = await authService.login(identifier, password);

      res.status(200).json({
        success: true,
        message: "Login successful",
        data: loginData, // returns user + accessToken + refreshToken
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Refresh Token (Get new access token)
   */
  refreshToken: async (req, res, next) => {
    try {
      const { refreshToken } = req.body;
      const newTokens = await authService.refreshSession(refreshToken);

      res.status(200).json({
        success: true,
        message: "Token refreshed successfully",
        data: newTokens,
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Logout (Invalidate Session)
   */
  logout: async (req, res, next) => {
    try {
      const userId = req.user.id;
      await authService.logout(userId);

      res.status(200).json({
        success: true,
        message: "Logged out successfully",
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Forgot Password → Sends OTP
   */
  forgotPassword: async (req, res, next) => {
    try {
      const { identifier } = req.body;
      await authService.generatePasswordResetOtp(identifier);

      res.status(200).json({
        success: true,
        message: "Password reset OTP sent successfully.",
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Verify Reset OTP + Set New Password
   */
  resetPassword: async (req, res, next) => {
    try {
      const { identifier, otp, newPassword } = req.body;
      await authService.resetPassword(identifier, otp, newPassword);

      res.status(200).json({
        success: true,
        message: "Password updated successfully.",
      });
    } catch (err) {
      next(err);
    }
  },

  /**
   * Route Guard: Determines navigation after app loads
   * - If session active → Homepage
   * - If not → Login page
   */
  checkSession: async (req, res, next) => {
    try {
      if (!req.user) {
        return res.status(200).json({
          loggedIn: false,
          redirect: "Login Page",
        });
      }

      const kycStatus = await kycService.getStatus(req.user.id);

      res.status(200).json({
        loggedIn: true,
        redirect: "Homepage",
        kycStatus,
      });
    } catch (err) {
      next(err);
    }
  },
};

export default AuthController;
