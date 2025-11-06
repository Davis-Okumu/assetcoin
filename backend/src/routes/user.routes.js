// src/routes/user.routes.js

import { Router } from "express";
import UserController from "../controllers/user.controller.js";
import authMiddleware from "../middlewares/auth.middleware.js";
import roleMiddleware from "../middlewares/role.middleware.js";

const router = Router();

/**
 * USER ROUTES
 * These routes require the user to be authenticated.
 * They handle:
 * - Profile info
 * - Wallet summary
 * - Notifications preferences
 * - Account security actions
 */

// -----------------------------------------
// PROFILE & ACCOUNT INFO
// -----------------------------------------

/**
 * @route GET /user/profile
 * Get logged-in user profile info
 */
router.get("/profile", authMiddleware.authenticateUser, UserController.getProfile);

/**
 * @route PUT /user/profile
 * Update user profile (name, phone, email, picture if allowed)
 */
router.put("/profile", authMiddleware.authenticateUser, UserController.updateProfile);

/**
 * @route PUT /user/profile/photo
 * Update profile picture
 */
router.put("/profile/photo", authMiddleware.authenticateUser, UserController.updateProfilePhoto);

// -----------------------------------------
// ACCOUNT SECURITY & SETTINGS
// -----------------------------------------

/**
 * @route PUT /user/change-password
 */
router.put("/change-password", authMiddleware.authenticateUser, UserController.changePassword);

/**
 * @route GET /user/download-data
 * User requests full personal data export (GDPR-style transparency)
 */
router.get("/download-data", authMiddleware.authenticateUser, UserController.downloadUserData);

/**
 * @route DELETE /user/deactivate
 * Temporarily disable account
 */
router.delete("/deactivate", authMiddleware.authenticateUser, UserController.deactivateAccount);

/**
 * @route DELETE /user/delete
 * Permanently delete account
 * (confirmation process should happen in UI)
 */
router.delete("/delete", authMiddleware.authenticateUser, UserController.deleteAccount);

// -----------------------------------------
// NOTIFICATIONS & DELIVERY PREFERENCES
// -----------------------------------------

/**
 * @route GET /user/notifications
 * Retrieve notifications: New, Viewed, filters (System/Trading/Wallet)
 */
router.get("/notifications", authMiddleware.authenticateUser, UserController.getNotifications);

/**
 * @route PUT /user/notifications/mark-read
 * Mark notification(s) as read
 */
router.put("/notifications/mark-read", authMiddleware.authenticateUser, UserController.markNotificationsRead);

/**
 * @route PUT /user/notification-preferences
 * Update how the user wants to receive alerts: SMS, Email, In-app
 */
router.put("/notification-preferences", authMiddleware.authenticateUser, UserController.updateNotificationPreferences);

// -----------------------------------------
// WALLET SUMMARY (for Homepage + Wallet Page)
// -----------------------------------------

/**
 * @route GET /user/wallet
 * Get user's balances and transaction history
 */
router.get("/wallet", authMiddleware.authenticateUser, UserController.getWalletSummary);

/**
 * @route GET /user/transactions
 * Fetch transaction history (paginated for mobile efficiency)
 */
router.get("/transactions", authMiddleware.authenticateUser, UserController.getTransactionHistory);

export default router;