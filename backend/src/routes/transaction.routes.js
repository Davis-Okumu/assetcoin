// src/routes/transaction.routes.js
import express from "express";
import TransactionController from "../controllers/transaction.controller.js";
import authMiddleware from "../middlewares/auth.middleware.js";

const transactionRouter = express.Router();

/**
 * TRANSACTION ROUTES
 * Handles:
 * - Transaction history
 * - Deposits and withdrawals
 * - Currency conversion
 * - Transaction details
 */

// Get user's transaction history
transactionRouter.get("/", authMiddleware.authenticateUser, TransactionController.getTransactionHistory);

// Get specific transaction details
transactionRouter.get("/:transactionId", authMiddleware.authenticateUser, TransactionController.getTransaction);

// Deposit funds
transactionRouter.post("/deposit", authMiddleware.authenticateUser, TransactionController.deposit);

// Withdraw funds
transactionRouter.post("/withdraw", authMiddleware.authenticateUser, TransactionController.withdraw);

// Convert currency (fiat <-> tokens)
transactionRouter.post("/convert", authMiddleware.authenticateUser, TransactionController.convertCurrency);

// Get wallet summary
transactionRouter.get("/wallet/summary", authMiddleware.authenticateUser, TransactionController.getWalletSummary);

// Default export for the router
export default transactionRouter;