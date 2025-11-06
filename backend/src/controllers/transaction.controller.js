// src/controllers/transaction.controller.js
import TransactionService from "../services/transaction.service.js";
import WalletService from "../services/wallet.service.js";

class TransactionController {
  // -------------------------------
  // 1. Get User Transaction History
  // -------------------------------
  static async getTransactionHistory(req, res) {
    try {
      const userId = req.user.id;
      const transactions = await TransactionService.getUserTransactions(userId);
      res.status(200).json({ transactions });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 2. Deposit Funds
  // -------------------------------
  static async deposit(req, res) {
    try {
      const userId = req.user.id;
      const { amount, method } = req.body; // method can be "bank", "mobileMoney", etc.

      const transaction = await TransactionService.deposit(userId, amount, method);
      res.status(201).json({ message: "Deposit successful", transaction });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 3. Withdraw Funds
  // -------------------------------
  static async withdraw(req, res) {
    try {
      const userId = req.user.id;
      const { amount, method } = req.body; // method can be "bank", "mobileMoney", etc.

      const transaction = await TransactionService.withdraw(userId, amount, method);
      res.status(201).json({ message: "Withdrawal successful", transaction });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 4. Convert Between Fiat and Tokens
  // -------------------------------
  static async convertCurrency(req, res) {
    try {
      const userId = req.user.id;
      const { fromType, toType, amount } = req.body; // fromType/toType = "fiat" or "token"

      const conversion = await TransactionService.convert(userId, fromType, toType, amount);
      res.status(200).json({ message: "Conversion successful", conversion });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 5. Get Transaction Details
  // -------------------------------
  static async getTransaction(req, res) {
    try {
      const { transactionId } = req.params;
      const transaction = await TransactionService.getTransactionById(transactionId);

      if (!transaction) return res.status(404).json({ message: "Transaction not found" });

      res.status(200).json({ transaction });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 6. Get Wallet Summary (Fiat + Tokens)
  // -------------------------------
  static async getWalletSummary(req, res) {
    try {
      const userId = req.user.id;
      const wallet = await WalletService.getWalletByUser(userId);
      res.status(200).json({ wallet });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

// -------------------------------
// 7. Create Transaction (Generic)
// -------------------------------
static async createTransaction(req, res) {
  try {
    const userId = req.user.id;
    const transactionData = req.body;

    const transaction = await TransactionService.createTransaction({
      ...transactionData,
      userId
    });

    res.status(201).json({ 
      success: true,
      message: "Transaction created successfully", 
      data: transaction 
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ 
      success: false,
      message: error.message 
    });
  }
}

// -------------------------------
// 8. List Token Transactions
// -------------------------------
static async listTokenTransactions(req, res) {
  try {
    const { tokenId } = req.params;
    const userId = req.user.id;
    const { page = 1, limit = 20 } = req.query;

    const transactions = await TransactionService.getTokenTransactions(tokenId, {
      userId,
      page: parseInt(page),
      limit: parseInt(limit)
    });

    res.status(200).json({ 
      success: true,
      data: transactions 
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ 
      success: false,
      message: error.message 
    });
  }
}
}

export default TransactionController;
