// src/routes/market.routes.js

import { Router } from "express";
import { MarketController } from "../controllers/market.controller.js";
import { authMiddleware } from "../middlewares/auth.middleware.js";

const router = Router();

/**
 * MARKETPLACE ROUTES
 * Handles:
 * - Viewing all tokenized assets in the marketplace
 * - Searching/filtering assets
 * - Sorting listings
 * - Fetching specific asset details
 */

// -----------------------------------------
// GET ALL MARKET ASSETS
// -----------------------------------------
/**
 * @route GET /market
 * Returns all tokenized assets available for trading
 * Optional query params: type, status, minValue, maxValue, sort
 */
router.get("/", authMiddleware, MarketController.getAllAssets);

// -----------------------------------------
// GET ASSET DETAILS
// -----------------------------------------
/**
 * @route GET /market/:assetId
 * Returns details for a specific asset
 */
router.get("/:assetId", authMiddleware, MarketController.getAssetById);

// -----------------------------------------
// SEARCH & FILTER ASSETS
// -----------------------------------------
/**
 * @route GET /market/search
 * Query params: 
 * - type: land, livestock, produce, etc.
 * - minTokens, maxTokens
 * - ownerId
 * - sortBy: newest, priceAsc, priceDesc
 */
router.get("/search", authMiddleware, MarketController.searchAssets);

export default router;
