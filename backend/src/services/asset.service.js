// src/services/asset.service.js
import assetRepo from "../repositories/asset.repo.js";
import tokenRepo from "../repositories/token.repo.js";
import notificationRepo from "../repositories/notification.repo.js";
import { v4 as uuidv4 } from "uuid";

class AssetService {
  /**
   * Create new asset (draft or full submission)
   */
  async createAsset(assetData, userId, isDraft = false) {
    const payload = {
      ...assetData,
      ownerId: userId,
      status: isDraft ? "pending" : "pending", // same, but draft UI logic will happen elsewhere
    };

    const asset = await assetRepo.create(payload);

    // Notify user
    await notificationRepo.create({
      userId,
      type: "system",
      message: `Your asset "${asset.title}" has been submitted for review.`,
    });

    return asset;
  }

  /**
   * Get all assets belonging to user
   */
  async getUserAssets(userId) {
    return await assetRepo.findByOwner(userId);
  }

  /**
   * Get single asset details (with optional relations)
   */
  async getAssetById(assetId) {
    return await assetRepo.findById(assetId);
  }

  /**
   * Update asset details — only if still pending
   */
  async updateAsset(assetId, userId, updates) {
    const asset = await assetRepo.findById(assetId);
    if (!asset) throw new Error("Asset not found");
    if (asset.ownerId !== userId) throw new Error("Not authorized");
    if (asset.status !== "pending") throw new Error("Asset already reviewed");

    return await assetRepo.update(assetId, updates);
  }

  /**
   * Admin approves or rejects asset
   */
  async reviewAsset(assetId, status, reason = null) {
    if (!["approved", "rejected"].includes(status)) {
      throw new Error("Invalid status");
    }

    const asset = await assetRepo.findById(assetId);
    if (!asset) throw new Error("Asset not found");

    await assetRepo.update(assetId, { status });

    // Notify owner
    await notificationRepo.create({
      userId: asset.ownerId,
      type: "system",
      message:
        status === "approved"
          ? `Your asset "${asset.title}" has been approved.`
          : `Your asset "${asset.title}" was rejected. Reason: ${reason}`,
    });

    return { assetId, status };
  }

  /**
   * Tokenize asset (after approval)
   */
  async tokenizeAsset(assetId, totalSupply) {
    const asset = await assetRepo.findById(assetId);
    if (!asset) throw new Error("Asset not found");
    if (asset.status !== "approved") throw new Error("Asset must be approved first");

    // Create token entry
    const token = await tokenRepo.create({
      assetId,
      tokenId: uuidv4(),
      totalSupply,
    });

    // Update asset status
    await assetRepo.update(assetId, { status: "tokenized" });

    // Notify owner
    await notificationRepo.create({
      userId: asset.ownerId,
      type: "trading",
      message: `Your asset "${asset.title}" has been tokenized and is now tradable.`,
    });

    return token;
  }

  /**
   * Marketplace listing (search & filter)
   */
  async getMarketplaceAssets(filters = {}) {
    const { type, status = "tokenized" } = filters;
    return await assetRepo.search({ type, status });
  }
}

export default new AssetService();
