// src/routes/asset.routes.js

import { Router } from "express";
import AssetController from "../controllers/asset.controller.js";
import authMiddleware from "../middlewares/auth.middleware.js";
import roleMiddleware from "../middlewares/role.middleware.js";
import multerUploadMiddleware from "../middlewares/multerUpload.middleware.js";

const router = Router();

/**
 * ASSET ROUTES
 * Handles:
 * - Listing assets
 * - Uploading assets
 * - Drafts
 * - Admin approval workflow
 */

// -----------------------------------------
// LIST USER ASSETS (Assets Page)
// -----------------------------------------
/**
 * @route GET /assets
 * Returns all assets for logged-in user
 */
router.get("/", authMiddleware.authenticateUser, AssetController.getUserAssets);

// -----------------------------------------
// UPLOAD NEW ASSET / SAVE DRAFT
// -----------------------------------------
/**
 * @route POST /assets
 * Upload new asset
 * Handles photos + valuation documents
 * Optionally saves as draft
 */
router.post(
  "/",
  authMiddleware.authenticateUser,
  multerUploadMiddleware.fields([
    { name: "photos", maxCount: 5 },
    { name: "valuationDocs", maxCount: 3 }
  ]),
  AssetController.createAsset
);

/**
 * @route PUT /assets/:id/draft
 * Save or update draft before submission
 */
router.put("/:id/draft", authMiddleware.authenticateUser, AssetController.saveDraft);

// -----------------------------------------
// VIEW SINGLE ASSET DETAILS
// -----------------------------------------
/**
 * @route GET /assets/:id
 * Fetch single asset details
 */
router.get("/:id", authMiddleware.authenticateUser, AssetController.getAssetById);

// -----------------------------------------
// ADMIN APPROVAL / REJECTION
// -----------------------------------------
/**
 * @route PUT /assets/:id/approve
 * Only admin can approve asset
 */
router.put(
  "/:id/approve",
  authMiddleware.authenticateUser,
  roleMiddleware.restrictTo("admin"),
  AssetController.approveAsset
);

/**
 * @route PUT /assets/:id/reject
 * Only admin can reject asset, must provide reason
 */
router.put(
  "/:id/reject",
  authMiddleware.authenticateUser,
  roleMiddleware.restrictTo("admin"),
  AssetController.rejectAsset
);

export default router;