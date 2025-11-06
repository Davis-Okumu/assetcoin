import walletRepo from "../repositories/wallet.repo.js";
import transactionRepo from "../repositories/transaction.repo.js";
import tokenRepo from "../repositories/token.repo.js";
import userRepo from "../repositories/user.repo.js";
import NotificationService, { NOTIFICATION_MESSAGES } from "./notification.service.js";

class WalletService {
  /**
   * Get wallet summary for a user
   * Includes: fiat balance, token balances, total asset value
   * @param {number} userId
   */
  async getWalletSummary(userId) {
    const wallet = await walletRepo.findByUserId(userId);
    if (!wallet) {
      throw new Error("Wallet not found for user");
    }

    // Fetch token balances
    const tokenHoldings = await transactionRepo.getUserTokenHoldings(userId);

    // Calculate total token value (assuming tokenRepo has getTokenPrice)
    let totalTokenValue = 0;
    for (const t of tokenHoldings) {
      const tokenPrice = await tokenRepo.getTokenPrice(t.tokenId);
      totalTokenValue += t.amount * tokenPrice;
    }

    const totalAssetValue = wallet.fiatBalance + totalTokenValue;

    return {
      fiatBalance: wallet.fiatBalance,
      tokenHoldings,
      totalAssetValue,
    };
  }

  /**
   * Deposit fiat into a user's wallet
   * @param {number} userId
   * @param {number} amount
   */
  async depositFiat(userId, amount) {
    if (amount <= 0) throw new Error("Deposit amount must be positive");

    const wallet = await walletRepo.findByUserId(userId);
    if (!wallet) throw new Error("Wallet not found");

    wallet.fiatBalance += amount;
    await walletRepo.updateWallet(wallet.id, { fiatBalance: wallet.fiatBalance });

    // Record deposit transaction
    await transactionRepo.createTransaction({
      tokenId: null,
      fromUserId: null,
      toUserId: userId,
      amount,
      type: "deposit",
    });

    // Notify user
    await NotificationService.sendPredefined(userId, "WALLET", "DEPOSIT");

    return wallet;
  }

  /**
   * Withdraw fiat from a user's wallet
   * @param {number} userId
   * @param {number} amount
   */
  async withdrawFiat(userId, amount) {
    if (amount <= 0) throw new Error("Withdrawal amount must be positive");

    const wallet = await walletRepo.findByUserId(userId);
    if (!wallet) throw new Error("Wallet not found");

    if (wallet.fiatBalance < amount) {
      throw new Error("Insufficient balance");
    }

    wallet.fiatBalance -= amount;
    await walletRepo.updateWallet(wallet.id, { fiatBalance: wallet.fiatBalance });

    // Record withdrawal transaction
    await transactionRepo.createTransaction({
      tokenId: null,
      fromUserId: userId,
      toUserId: null,
      amount,
      type: "withdrawal",
    });

    // Notify user
    await NotificationService.sendPredefined(userId, "WALLET", "WITHDRAWAL");

    return wallet;
  }

  /**
   * Transfer tokens between users
   * @param {number} fromUserId
   * @param {number} toUserId
   * @param {number} tokenId
   * @param {number} amount
   */
  async transferTokens(fromUserId, toUserId, tokenId, amount) {
    if (amount <= 0) throw new Error("Transfer amount must be positive");

    const senderBalance = await transactionRepo.getUserTokenBalance(fromUserId, tokenId);
    if (senderBalance < amount) throw new Error("Insufficient token balance");

    // Deduct from sender
    await transactionRepo.createTransaction({
      tokenId,
      fromUserId,
      toUserId,
      amount,
      type: "transfer",
    });

    // Notify both parties
    await NotificationService.createNotification({
      userId: fromUserId,
      type: "trading",
      message: `You sent ${amount} tokens of ${tokenId} to user ${toUserId}.`,
    });

    await NotificationService.createNotification({
      userId: toUserId,
      type: "trading",
      message: `You received ${amount} tokens of ${tokenId} from user ${fromUserId}.`,
    });

    return { fromUserId, toUserId, tokenId, amount };
  }

  /**
   * Get full transaction history for a user
   * @param {number} userId
   * @param {Object} filters
   */
  async getTransactionHistory(userId, filters = {}) {
    return await transactionRepo.findByUser(userId, filters);
  }

  /**
   * Auto-update total asset value based on market changes
   * This could be called periodically or via a cron job
   * @param {number} userId
   */
  async updateTotalAssetValue(userId) {
    const summary = await this.getWalletSummary(userId);
    await walletRepo.updateWallet(userId, { totalAssetValue: summary.totalAssetValue });
    return summary.totalAssetValue;
  }
}

// Default export
export default new WalletService();
