// src/routes/block.routes.js
import express from "express";
import authMiddleware from "../middlewares/auth.middleware.js";
import roleMiddleware from "../middlewares/role.middleware.js";
import BlockController from "../controllers/block.controller.js";

const router = express.Router();

// Apply authentication to all blockchain routes
router.use(authMiddleware.authenticateUser);

/**
 * @route   GET /block/recent
 * @desc    List the most recent N blocks (default 10)
 * @access  Authenticated users
 */
router.get("/recent", BlockController.getRecentBlocks);

/**
 * @route   GET /block/stats
 * @desc    Get blockchain statistics (current height, hash rate, latest timestamp)
 * @access  Admin only
 */
router.get(
  "/stats",
  roleMiddleware.restrictTo("admin"),
  BlockController.getBlockchainStats
);

/**
 * @route   GET /block/verify
 * @desc    Verify blockchain integrity
 * @access  Admin only
 */
router.get(
  "/verify",
  roleMiddleware.restrictTo("admin"),
  BlockController.verifyChain
);

/**
 * @route   GET /block/latest
 * @desc    Get the latest block
 * @access  Authenticated users
 */
router.get("/latest", BlockController.getLatestBlock);

/**
 * @route   GET /block/all
 * @desc    Get all blocks
 * @access  Authenticated users
 */
router.get("/all", BlockController.getAllBlocks);

/**
 * @route   GET /block/search
 * @desc    Search blocks by asset or token
 * @access  Authenticated users
 */
router.get("/search", BlockController.searchBlocks);

/**
 * @route   GET /block/:hash
 * @desc    Fetch block details by block hash
 * @access  Authenticated users
 */
router.get("/:hash", BlockController.getBlockByHash);

/**
 * @route   GET /block/height/:num
 * @desc    Fetch block details by block height
 * @access  Authenticated users
 */
router.get("/height/:num", BlockController.getBlockByHeight);

/**
 * @route   GET /block/tx/:txHash
 * @desc    Fetch the block that contains a specific transaction
 * @access  Authenticated users
 */
router.get("/tx/:txHash", BlockController.getBlockByTransaction);

/**
 * @route   GET /block/transactions/:blockId
 * @desc    Get all transactions in a specific block
 * @access  Authenticated users
 */
router.get("/transactions/:blockId", BlockController.getBlockTransactions);

/**
 * @route   POST /block/mine
 * @desc    Mine a new block
 * @access  Admin only
 */
router.post(
  "/mine",
  roleMiddleware.restrictTo("admin"),
  BlockController.mineBlock
);

export default router;