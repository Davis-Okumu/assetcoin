// src/controllers/token.controller.js
import TokenService from "../services/token.service.js";
import AssetService from "../services/asset.service.js";

class TokenController {
  // -------------------------------
  // 1. Mint Token for an Asset
  // -------------------------------
  static async mintToken(req, res) {
    try {
      const { assetId, totalSupply } = req.body;
      const userId = req.user.id;

      // Ensure user owns the asset
      const asset = await AssetService.getAssetById(assetId);
      if (asset.ownerId !== userId) {
        return res.status(403).json({ message: "Not authorized to mint token for this asset" });
      }

      // Mint token
      const token = await TokenService.mintToken(assetId, totalSupply);

      return res.status(201).json({ message: "Token minted successfully", token });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 2. Get All Tokens Owned by User
  // -------------------------------
  static async getUserTokens(req, res) {
    try {
      const userId = req.user.id;
      const tokens = await TokenService.getTokensByUser(userId);
      res.status(200).json({ tokens });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 3. Get Token Details
  // -------------------------------
  static async getToken(req, res) {
    try {
      const { tokenId } = req.params;
      const token = await TokenService.getTokenById(tokenId);
      if (!token) return res.status(404).json({ message: "Token not found" });
      res.status(200).json({ token });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 4. Marketplace: List All Tokens
  // -------------------------------
  static async listMarketplaceTokens(req, res) {
    try {
      const { type, assetTitle } = req.query; // optional filters
      const tokens = await TokenService.listMarketplace({ type, assetTitle });
      res.status(200).json({ tokens });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 5. Buy Tokens
  // -------------------------------
  static async buyToken(req, res) {
    try {
      const { tokenId, amount } = req.body;
      const buyerId = req.user.id;

      const transaction = await TokenService.buyToken(tokenId, buyerId, amount);
      res.status(200).json({ message: "Token purchase successful", transaction });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }

  // -------------------------------
  // 6. Sell / Transfer Tokens
  // -------------------------------
  static async transferToken(req, res) {
    try {
      const { tokenId, toUserId, amount } = req.body;
      const fromUserId = req.user.id;

      const transaction = await TokenService.transferToken(tokenId, fromUserId, toUserId, amount);
      res.status(200).json({ message: "Token transferred successfully", transaction });
    } catch (error) {
      console.error(error);
      res.status(500).json({ message: error.message });
    }
  }
// -------------------------------
// 7. Get Token Balance
// -------------------------------
static async getTokenBalance(req, res) {
  try {
    const userId = req.user.id;
    const balance = await TokenService.getUserTokenBalance(userId);
    res.status(200).json({ 
      success: true,
      data: balance 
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
// 8. Sell Tokens
// -------------------------------
static async sellTokens(req, res) {
  try {
    const { tokenId, amount } = req.body;
    const sellerId = req.user.id;

    const transaction = await TokenService.sellToken(tokenId, sellerId, amount);
    res.status(200).json({ 
      success: true,
      message: "Tokens sold successfully", 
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
// 9. Get Transaction History
// -------------------------------
static async getTransactionHistory(req, res) {
  try {
    const userId = req.user.id;
    const { page = 1, limit = 20, type } = req.query;

    const history = await TokenService.getTokenTransactionHistory(userId, {
      page: parseInt(page),
      limit: parseInt(limit),
      type
    });

    res.status(200).json({ 
      success: true,
      data: history 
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

export default TokenController;
