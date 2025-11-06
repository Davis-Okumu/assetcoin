// src/controllers/wallet.controller.js
import WalletService from "../services/wallet.service.js";

const WalletController = {
  // -------------------------------
  // 1. Get wallet summary for dashboard
  // -------------------------------
  getWalletSummary: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const summary = await WalletService.getWalletSummary(userId);

      res.status(200).json({
        success: true,
        message: "Wallet summary retrieved successfully",
        data: summary, // { fiatBalance, tokenBalance, totalAssetValue }
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 2. Get transaction history
  // -------------------------------
  getTransactionHistory: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { page = 1, limit = 20, type } = req.query; // type can be "deposit", "withdrawal", "conversion"

      const transactions = await WalletService.getTransactionHistory(userId, {
        page: parseInt(page),
        limit: parseInt(limit),
        type,
      });

      res.status(200).json({
        success: true,
        message: "Transaction history retrieved successfully",
        data: transactions,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 3. Deposit funds (fiat or token)
  // -------------------------------
  depositFunds: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { amount, currency, method } = req.body; // currency: "USD", "XAUUSD", etc.

      const deposit = await WalletService.depositFunds(userId, {
        amount,
        currency,
        method, // e.g., "mpesa", "bank transfer", "crypto"
      });

      res.status(201).json({
        success: true,
        message: "Deposit successful",
        data: deposit,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 4. Withdraw funds
  // -------------------------------
  withdrawFunds: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { amount, currency, destination } = req.body; // destination: bank account, mobile wallet

      const withdrawal = await WalletService.withdrawFunds(userId, {
        amount,
        currency,
        destination,
      });

      res.status(201).json({
        success: true,
        message: "Withdrawal successful",
        data: withdrawal,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 5. Convert between fiat and token
  // -------------------------------
  convertFunds: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { fromCurrency, toCurrency, amount } = req.body;

      const conversion = await WalletService.convertFunds(userId, {
        fromCurrency,
        toCurrency,
        amount,
      });

      res.status(201).json({
        success: true,
        message: "Conversion successful",
        data: conversion,
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 6. Get wallet balance for a specific currency
  // -------------------------------
  getBalanceByCurrency: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const { currency } = req.params;

      const balance = await WalletService.getBalanceByCurrency(userId, currency);

      res.status(200).json({
        success: true,
        message: `${currency} balance retrieved successfully`,
        data: { balance },
      });
    } catch (err) {
      next(err);
    }
  },

  // -------------------------------
  // 7. Get total asset value (auto-updated with market prices)
  // -------------------------------
  getTotalAssetValue: async (req, res, next) => {
    try {
      const userId = req.user.id;
      const totalValue = await WalletService.getTotalAssetValue(userId);

      res.status(200).json({
        success: true,
        message: "Total asset value retrieved successfully",
        data: { totalValue },
      });
    } catch (err) {
      next(err);
    }
  },
};

export default WalletController;
