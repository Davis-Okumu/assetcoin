// src/services/block.service.js
import blockRepo from "../repositories/block.repo.js";
import crypto from "crypto";

class BlockService {
  /**
   * Create a new block for a transaction
   * @param {number} transactionId
   * @param {string} txHash
   */
  async createBlock(transactionId, txHash) {
    const lastBlock = await blockRepo.getLastBlock();
    const previousHash = lastBlock ? lastBlock.current_hash : "GENESIS_BLOCK";

    const currentHash = this.generateHash(previousHash + txHash + Date.now());

    const block = await blockRepo.createBlock({
      transactionId,
      previousHash,
      currentHash,
    });

    return block;
  }

  /**
   * Fetch all blocks
   */
  async getAllBlocks() {
    return await blockRepo.getAllBlocks();
  }

  /**
   * Fetch latest block
   */
  async getLastBlock() {
    return await blockRepo.getLastBlock();
  }

  /**
   * Fetch blocks by transactionId
   * @param {number} transactionId
   */
  async getBlocksByTransaction(transactionId) {
    return await blockRepo.getBlocksByTransaction(transactionId);
  }

  /**
   * Validate blockchain integrity
   * Ensures each block's previousHash matches the actual hash
   */
  async validateChain() {
    const blocks = await blockRepo.getAllBlocks();
    for (let i = 1; i < blocks.length; i++) {
      const prev = blocks[i - 1];
      const current = blocks[i];
      if (current.previous_hash !== prev.current_hash) {
        throw new Error(`Blockchain compromised at block id ${current.id}`);
      }
    }
    return true;
  }

  /**
   * Generate SHA-256 hash
   * @param {string} data
   */
  generateHash(data = crypto.randomUUID()) {
    return crypto.createHash("sha256").update(data).digest("hex");
  }
}

// Default export instance
export default new BlockService();
