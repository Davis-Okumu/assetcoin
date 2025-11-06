// src/routes/wallet.routes.js

import { Router } from "express";
import { WalletController } from "../controllers/wallet.controller.js";
import { authMiddleware } from "../middlewares/auth.middleware.js";
import { otpVerificationMiddleware } from "../middlewares/otpVerification.middleware.js";

const router = Router();

/**
 * WALLET ROUTES
 * Handles:
 * - Viewing balances
 * - Deposits & Withdrawals
 * - Conversions
 * - Transaction history
 */

// -----------------------------------------
// WALLET SUMMARY (Homepage + Wallet Page)
// -----------------------------------------

/**
 * @route GET /wallet/summary
 * Returns fiat balance, token balance, and total asset value
 */
router.get("/summary", authMiddleware, WalletController.getWalletSummary);

// -----------------------------------------
// TRANSACTION HISTORY
// -----------------------------------------

/**
 * @route GET /wallet/transactions
 * Paginated transaction history
 */
router.get("/transactions", authMiddleware, WalletController.getTransactionHistory);

// -----------------------------------------
// DEPOSITS (Mobile Money, Bank, Crypto, etc.)
// -----------------------------------------

/**
 * @route POST /wallet/deposit
 * Initiate deposit request (e.g., M-PESA STK push, bank invoice, crypto address)
 */
router.post("/deposit", authMiddleware, WalletController.initiateDeposit);

/**
 * @route POST /wallet/deposit/confirm
 * Confirm payment callback (e.g., from mobile money gateway)
 * This route may *not* require auth depending on payment provider callback design
 */
router.post("/deposit/confirm", WalletController.confirmDepositCallback);

// -----------------------------------------
// WITHDRAWALS (Security Critical)
// -----------------------------------------

/**
 * @route POST /wallet/withdraw
 * Requires OTP verification for security
 * Sends withdrawal request to admin or automated settlement system
 */
router.post(
  "/withdraw",
  authMiddleware,
  otpVerificationMiddleware,
  WalletController.requestWithdrawal
);

// -----------------------------------------
// TOKEN ↔ FIAT CONVERSION
// -----------------------------------------

/**
 * @route POST /wallet/convert
 * Convert fiat to token or token to fiat at current market valuation
 */
router.post("/convert", authMiddleware, WalletController.convertTokens);

// -----------------------------------------
// EXPORT TRANSACTIONS
// -----------------------------------------

/**
 * @route GET /wallet/export
 * Export transaction history to PDF / CSV
 */
router.get("/export", authMiddleware, WalletController.exportTransactionHistory);

export default router;
