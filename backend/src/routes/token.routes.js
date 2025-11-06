// src/routes/token.routes.js

import { Router } from "express";
import TokenController from "../controllers/token.controller.js";
import authMiddleware from "../middlewares/auth.middleware.js";
import roleMiddleware from "../middlewares/role.middleware.js";

const router = Router();

/**
 * TOKEN ROUTES
 * Handles:
 * - Token minting after asset approval (Admin trigger)
 * - Viewing own token balance
 * - Transferring tokens P2P
 * - Buying/Selling tokens (Trading page)
 * - Token transaction history
 */

// -----------------------------------------
// VIEW TOKEN BALANCE (Wallet Page)
// -----------------------------------------
/**
 * @route GET /tokens/balance
 * Get total and per-asset token balances for user
 */
router.get("/balance", authMiddleware.authenticateUser, TokenController.getTokenBalance);

// -----------------------------------------
// TOKEN MINTING (Automatically after asset approval)
// ENFORCED BY ADMIN ONLY
// -----------------------------------------
/**
 * @route POST /tokens/mint
 * Body: { assetId }
 * Triggered when admin approves an asset
 */
router.post(
  "/mint",
  authMiddleware.authenticateUser,
  roleMiddleware.restrictTo("admin"),
  TokenController.mintToken
);

// -----------------------------------------
// TRANSFER TOKENS (P2P)
// -----------------------------------------
/**
 * @route POST /tokens/transfer
 * Body: { toUserId, tokenAmount }
 * Used for user-to-user token transfers
 */
router.post("/transfer", authMiddleware.authenticateUser, TokenController.transferToken);

// -----------------------------------------
// BUY TOKENS (Trading Page)
// -----------------------------------------
/**
 * @route POST /tokens/buy
 * Body: { assetId, tokenAmount }
 * Deduct fiat -> credit tokens
 */
router.post("/buy", authMiddleware.authenticateUser, TokenController.buyToken);

// -----------------------------------------
// SELL TOKENS (Trading Page)
// -----------------------------------------
/**
 * @route POST /tokens/sell
 * Body: { assetId, tokenAmount }
 * Burn tokens -> credit fiat
 */
router.post("/sell", authMiddleware.authenticateUser, TokenController.sellTokens);

// -----------------------------------------
// TOKEN TRANSACTION HISTORY
// -----------------------------------------
/**
 * @route GET /tokens/history
 * Shows all token movements for the user
 */
router.get("/history", authMiddleware.authenticateUser, TokenController.getTransactionHistory);

export default router;