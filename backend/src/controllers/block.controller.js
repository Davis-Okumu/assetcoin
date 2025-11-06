// src/controllers/block.controller.js
import BlockService from "../services/block.service.js";

const BlockController = {
  // Verify blockchain integrity
  verifyChain: async (req, res, next) => {
    try {
      const result = await BlockService.verifyBlockchain();
      res.status(200).json({
        success: true,
        message: "Blockchain verification completed",
        data: result,
      });
    } catch (err) {
      next(err);
    }
  },

  // Get all blocks
  getAllBlocks: async (req, res, next) => {
    try {
      const blocks = await BlockService.getAllBlocks();
      res.status(200).json({
        success: true,
        message: "Blocks retrieved successfully",
        data: { blocks },
      });
    } catch (err) {
      next(err);
    }
  },

  // Get block by number
  getBlockByNumber: async (req, res, next) => {
    try {
      const { blockNumber } = req.params;
      const block = await BlockService.getBlockByNumber(parseInt(blockNumber));
      res.status(200).json({
        success: true,
        message: "Block retrieved successfully",
        data: { block },
      });
    } catch (err) {
      next(err);
    }
  },

  // Get block by hash
  getBlockByHash: async (req, res, next) => {
    try {
      const { hash } = req.params;
      const block = await BlockService.getBlockByHash(hash);
      res.status(200).json({
        success: true,
        message: "Block retrieved successfully",
        data: { block },
      });
    } catch (err) {
      next(err);
    }
  },

  // Get latest block
  getLatestBlock: async (req, res, next) => {
    try {
      const block = await BlockService.getLatestBlock();
      res.status(200).json({
        success: true,
        message: "Latest block retrieved successfully",
        data: { block },
      });
    } catch (err) {
      next(err);
    }
  },

  // Get blockchain stats
  getBlockchainStats: async (req, res, next) => {
    try {
      const stats = await BlockService.getBlockchainStats();
      res.status(200).json({
        success: true,
        message: "Blockchain statistics retrieved successfully",
        data: stats,
      });
    } catch (err) {
      next(err);
    }
  },

  // Mine a new block
  mineBlock: async (req, res, next) => {
    try {
      const { data } = req.body;
      const block = await BlockService.mineBlock(data);
      res.status(201).json({
        success: true,
        message: "Block mined successfully",
        data: { block },
      });
    } catch (err) {
      next(err);
    }
  },

  // Get transactions of a block
  getBlockTransactions: async (req, res, next) => {
    try {
      const { blockId } = req.params;
      const transactions = await BlockService.getBlockTransactions(blockId);
      res.status(200).json({
        success: true,
        message: "Transactions retrieved successfully",
        data: { transactions },
      });
    } catch (err) {
      next(err);
    }
  },

  // Search blocks by asset or token
  searchBlocks: async (req, res, next) => {
    try {
      const { assetId, tokenId } = req.query;
      const blocks = await BlockService.searchBlocks(assetId, tokenId);
      res.status(200).json({
        success: true,
        message: "Blocks retrieved successfully",
        data: { blocks },
      });
    } catch (err) {
      next(err);
    }
  },
  // Add these to block.controller.js

// Get recent blocks
getRecentBlocks: async (req, res, next) => {
  try {
    const limit = parseInt(req.query.limit) || 10;
    const blocks = await BlockService.getRecentBlocks(limit);
    res.status(200).json({
      success: true,
      message: "Recent blocks retrieved successfully",
      data: { blocks },
    });
  } catch (err) {
    next(err);
  }
},

// Get block by height (block number)
getBlockByHeight: async (req, res, next) => {
  try {
    const { num } = req.params;
    const block = await BlockService.getBlockByNumber(parseInt(num));
    res.status(200).json({
      success: true,
      message: "Block retrieved successfully",
      data: { block },
    });
  } catch (err) {
    next(err);
  }
},

// Get block by transaction hash
getBlockByTransaction: async (req, res, next) => {
  try {
    const { txHash } = req.params;
    const block = await BlockService.getBlockByTransaction(txHash);
    res.status(200).json({
      success: true,
      message: "Block retrieved successfully",
      data: { block },
    });
  } catch (err) {
    next(err);
  }
},
};

export default BlockController;
