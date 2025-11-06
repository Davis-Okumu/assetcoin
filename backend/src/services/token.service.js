// src/services/token.service.js

import tokenRepo from "../repositories/token.repo.js";
import transactionRepo from "../repositories/transaction.repo.js";
import blockRepo from "../repositories/block.repo.js";
import walletRepo from "../repositories/wallet.repo.js";
import { v4 as uuidv4 } from "uuid";
import crypto from "crypto";

class TokenService {
  /**
   * Mint tokens for a successfully approved asset
   * @param {number} assetId
   * @param {number} totalSupply
   * @returns {Promise<Object>}
   */
  async mintToken(assetId, totalSupply) {
    const tokenId = uuidv4(); // Unique token identifier

    const token = await tokenRepo.createToken({
      assetId,
      tokenId,
      totalSupply,
    });

    return token;
  }

  /**
   * Get token details + total holders + total supply stats
   * @param {string} tokenId
   */
  async getTokenById(tokenId) {
    const token = await tokenRepo.getTokenByTokenId(tokenId);
    if (!token) throw new Error("Token not found");

    const holders = await walletRepo.getTokenHolders(token.id);

    return {
      ...token,
      totalHolders: holders.length,
    };
  }

  /**
   * Transfer tokens between users (Marketplace Buy/Sell)
   * Creates ledger entry + blockchain entry
   * @param {string} tokenId
   * @param {number} fromUserId
   * @param {number} toUserId
   * @param {number} amount
   */
  async transferToken(tokenId, fromUserId, toUserId, amount) {
    // Check sender's balance
    const fromWallet = await walletRepo.getUserTokenBalance(fromUserId, tokenId);
    if (!fromWallet || fromWallet.balance < amount) {
      throw new Error("Insufficient token balance");
    }

    // Deduct from sender
    await walletRepo.updateTokenBalance(fromUserId, tokenId, -amount);

    // Add to receiver
    await walletRepo.updateTokenBalance(toUserId, tokenId, +amount);

    // Create transaction ledger record
    const txHash = this.generateHash();
    const transaction = await transactionRepo.createTransaction({
      tokenId,
      fromUserId,
      toUserId,
      amount,
      txHash,
    });

    // Append to blockchain blocks
    await this.createBlock(transaction.id, txHash);

    return transaction;
  }

  /**
   * Blockchain: Create new block referencing previous hash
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
  generateHash(data = uuidv4()) {
    return crypto.createHash("sha256").update(data).digest("hex");
  }

  /**
   * List tokens in marketplace with optional filters
   */
  async listMarketplace(filters = {}) {
    return await tokenRepo.listTokens(filters);
  }

  /**
   * Get all tokens owned by a user
   */
  async getTokensByUser(userId) {
    return await walletRepo.getUserTokens(userId);
  }
}

// Default export
export default new TokenService();
