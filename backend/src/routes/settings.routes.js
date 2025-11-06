// src/routes/settings.routes.js

import { Router } from "express";
import { SettingsController } from "../controllers/settings.controller.js";
import { authMiddleware } from "../middlewares/auth.middleware.js";

const router = Router();

/**
 * SETTINGS ROUTES
 * Handles:
 * - Account info updates
 * - Password changes
 * - Downloading account data
 * - Account deactivation/deletion
 * - Notification preferences
 */

// -----------------------------------------
// UPDATE ACCOUNT INFORMATION
// -----------------------------------------
/**
 * @route PATCH /settings/account
 * Update user's account info (name, email, phone, etc.)
 */
router.patch("/account", authMiddleware, SettingsController.updateAccountInfo);

// -----------------------------------------
// CHANGE PASSWORD
// -----------------------------------------
/**
 * @route PATCH /settings/password
 * Change user's password
 */
router.patch("/password", authMiddleware, SettingsController.changePassword);

// -----------------------------------------
// DOWNLOAD ACCOUNT DATA
// -----------------------------------------
/**
 * @route GET /settings/download
 * Download user's account data for transparency
 */
router.get("/download", authMiddleware, SettingsController.downloadAccountData);

// -----------------------------------------
// DEACTIVATE ACCOUNT
// -----------------------------------------
/**
 * @route PATCH /settings/deactivate
 * Soft-deactivate the user's account
 */
router.patch("/deactivate", authMiddleware, SettingsController.deactivateAccount);

// -----------------------------------------
// DELETE ACCOUNT
// -----------------------------------------
/**
 * @route DELETE /settings/account
 * Permanently delete user's account
 */
router.delete("/account", authMiddleware, SettingsController.deleteAccount);

// -----------------------------------------
// UPDATE NOTIFICATION PREFERENCES
// -----------------------------------------
/**
 * @route PATCH /settings/notifications
 * User selects preferred notification delivery method(s):
 * Email, SMS, In-app
 */
router.patch(
  "/notifications",
  authMiddleware,
  SettingsController.updateNotificationPreferences
);

export default router;
