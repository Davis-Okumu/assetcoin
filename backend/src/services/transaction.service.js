import transactionRepo from "../repositories/transaction.repo.js";
import blockRepo from "../repositories/block.repo.js";
import walletRepo from "../repositories/wallet.repo.js";
import crypto from "crypto";

class TransactionService {
  /**
   * Record a token transaction between users
   * (for marketplace or transfers)
   * @param {Object} params
   * @param {number} params.tokenId
   * @param {number|null} params.fromUserId
   * @param {number} params.toUserId
   * @param {number} params.amount
   */
  async createTransaction({ tokenId, fromUserId = null, toUserId, amount }) {
    // Validate balances if fromUser exists
    if (fromUserId) {
      const fromBalance = await walletRepo.getTokenBalance(fromUserId, tokenId);
      if (!fromBalance || fromBalance < amount) {
        throw new Error("Insufficient token balance for sender");
      }

      await walletRepo.updateTokenBalance(fromUserId, tokenId, -amount);
    }

    // Credit to receiver
    await walletRepo.updateTokenBalance(toUserId, tokenId, +amount);

    // Generate transaction hash
    const txHash = this.generateHash();

    // Save transaction ledger entry
    const transaction = await transactionRepo.createTransaction({
      tokenId,
      fromUserId,
      toUserId,
      amount,
      txHash,
    });

    // Append to blockchain
    await this.createBlock(transaction.id, txHash);

    return transaction;
  }

  /**
   * Fetch all transactions for a user (sent & received)
   * @param {number} userId
   * @param {Object} filters
   */
  async getUserTransactions(userId, filters = {}) {
    return await transactionRepo.findByUser(userId, filters);
  }

  /**
   * Fetch all transactions for a specific token
   * @param {number} tokenId
   * @param {Object} filters
   */
  async getTokenTransactions(tokenId, filters = {}) {
    return await transactionRepo.findByToken(tokenId, filters);
  }

  /**
   * Blockchain: Create a new block referencing previous hash
   */
  async createBlock(transactionId, txHash) {
    const lastBlock = await blockRepo.getLastBlock();
    const previousHash = lastBlock ? lastBlock.current_hash : "GENESIS_BLOCK";

    const currentHash = this.generateHash(previousHash + txHash + Date.now());

    return await blockRepo.createBlock({
      transactionId,
      previousHash,
      currentHash,
    });
  }

  /**
   * Generate cryptographic hash
   */
  generateHash(data = crypto.randomUUID()) {
    return crypto.createHash("sha256").update(data).digest("hex");
  }
}

// Default export
export default new TransactionService();
