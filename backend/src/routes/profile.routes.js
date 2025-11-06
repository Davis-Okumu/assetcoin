// src/routes/profile.routes.js

import { Router } from "express";
import { ProfileController } from "../controllers/profile.controller.js";
import { authMiddleware } from "../middlewares/auth.middleware.js";
import { multerUploadMiddleware } from "../middlewares/multerUpload.middleware.js";

const router = Router();

/**
 * PROFILE ROUTES
 * Handles:
 * - Viewing/updating profile
 * - Uploading/changing profile picture
 * - Changing password
 * - Downloading account data
 * - Deactivating or deleting account
 */

// -----------------------------------------
// GET PROFILE INFO
// -----------------------------------------
/**
 * @route GET /profile
 * Returns the current logged-in user's profile data
 */
router.get("/", authMiddleware, ProfileController.getProfile);

// -----------------------------------------
// UPDATE PROFILE INFO
// -----------------------------------------
/**
 * @route PATCH /profile
 * Updates profile details like name, phone, email
 */
router.patch("/", authMiddleware, ProfileController.updateProfile);

// -----------------------------------------
// UPLOAD/CHANGE PROFILE PICTURE
// -----------------------------------------
/**
 * @route POST /profile/avatar
 * Uploads or updates the profile picture
 */
router.post(
  "/avatar",
  authMiddleware,
  multerUploadMiddleware.single("avatar"), // expects form-data with key "avatar"
  ProfileController.updateProfilePicture
);

// -----------------------------------------
// CHANGE PASSWORD
// -----------------------------------------
/**
 * @route PATCH /profile/password
 * Changes the current user's password
 */
router.patch("/password", authMiddleware, ProfileController.changePassword);

// -----------------------------------------
// DOWNLOAD ACCOUNT DATA
// -----------------------------------------
/**
 * @route GET /profile/download
 * Allows user to download their account data
 */
router.get("/download", authMiddleware, ProfileController.downloadAccountData);

// -----------------------------------------
// DEACTIVATE ACCOUNT
// -----------------------------------------
/**
 * @route PATCH /profile/deactivate
 * Soft-deactivates the user's account
 */
router.patch("/deactivate", authMiddleware, ProfileController.deactivateAccount);

// -----------------------------------------
// DELETE ACCOUNT
// -----------------------------------------
/**
 * @route DELETE /profile
 * Permanently deletes the user's account
 */
router.delete("/", authMiddleware, ProfileController.deleteAccount);

export default router;
