// src/controllers/kyc.controller.js
import KycService from "../services/kyc.service.js";

const KycController = {
  // -------------------------------
  // 1. Submit KYC documents
  // -------------------------------
  submitKycDocuments: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { nationalId, documents } = req.body; // documents can be images, PDFs, etc.

      const kycRecord = await KycService.submitDocuments(userId, {
        nationalId,
        documents,
      });

      res.status(201).json({
        success: true,
        message: "KYC documents submitted successfully",
        data: kycRecord,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 2. Get KYC status for a user
  // -------------------------------
  getKycStatus: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const status = await KycService.getStatus(userId);

      res.status(200).json({
        success: true,
        message: "KYC status retrieved successfully",
        data: { status },
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 3. Update KYC status (Admin Only)
  // -------------------------------
  updateKycStatus: async (req, res, next) => {
    try {
      const { userId, status, remarks } = req.body;

      const updatedRecord = await KycService.updateStatus(userId, status, remarks);

      res.status(200).json({
        success: true,
        message: "KYC status updated successfully",
        data: updatedRecord,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 4. Generate OTP for KYC verification
  // -------------------------------
  generateKycOtp: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { type } = req.body; // type: "email" or "phone"

      const otpResult = await KycService.generateOtp(userId, type);

      res.status(200).json({
        success: true,
        message: `OTP sent to your ${type} successfully`,
        data: otpResult,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 5. Verify OTP for KYC
  // -------------------------------
  verifyKycOtp: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { otp, type } = req.body;

      const verificationResult = await KycService.verifyOtp(userId, otp, type);

      res.status(200).json({
        success: true,
        message: "OTP verified successfully",
        data: verificationResult,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 6. Get KYC logs for a user
  // -------------------------------
  getKycLogs: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const logs = await KycService.getLogs(userId);

      res.status(200).json({
        success: true,
        message: "KYC logs retrieved successfully",
        data: logs,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 7. Admin: Get all pending KYC submissions
  // -------------------------------
  getPendingKycSubmissions: async (req, res, next) => {
    try {
      const submissions = await KycService.getPendingSubmissions();

      res.status(200).json({
        success: true,
        message: "Pending KYC submissions retrieved successfully",
        data: submissions,
      });
    } catch (err) {
      next(err);
    }
  },
};

export default KycController;
