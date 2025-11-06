// src/routes/trade.routes.js

import { Router } from "express";
import { TradeController } from "../controllers/trade.controller.js";
import { authMiddleware } from "../middlewares/auth.middleware.js";
import { roleMiddleware } from "../middlewares/role.middleware.js";

const router = Router();

/**
 * TRADE ROUTES
 * Handles:
 * - Buying tokens
 * - Selling tokens
 * - Viewing user's trades / history
 * - Trade confirmations
 */

// -----------------------------------------
// BUY TOKENS
// -----------------------------------------
/**
 * @route POST /trade/buy
 * Body: { assetId, quantity }
 * Auth required
 */
router.post("/buy", authMiddleware, roleMiddleware(["user"]), TradeController.buyTokens);

// -----------------------------------------
// SELL TOKENS
// -----------------------------------------
/**
 * @route POST /trade/sell
 * Body: { assetId, quantity }
 * Auth required
 */
router.post("/sell", authMiddleware, roleMiddleware(["user"]), TradeController.sellTokens);

// -----------------------------------------
// GET USER TRADE HISTORY
// -----------------------------------------
/**
 * @route GET /trade/history
 * Returns all trades executed by the logged-in user
 */
router.get("/history", authMiddleware, TradeController.getUserTradeHistory);

// -----------------------------------------
// GET SPECIFIC TRADE DETAILS
// -----------------------------------------
/**
 * @route GET /trade/:tradeId
 * Returns details for a specific trade
 */
router.get("/:tradeId", authMiddleware, TradeController.getTradeById);

export default router;
