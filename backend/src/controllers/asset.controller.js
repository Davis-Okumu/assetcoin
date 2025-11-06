// src/controllers/asset.controller.js
import AssetService from "../services/asset.service.js";

class AssetController {
  // -------------------------------
  // 1. Create / Upload New Asset
  // -------------------------------
  static async createAsset(req, res) {
    try {
      const userId = req.user.id; // assuming authentication middleware
      const assetData = req.body;

      const asset = await AssetService.createAsset(assetData, userId);

      return res.status(201).json({
        success: true,
        message: "Asset created successfully. Pending admin approval.",
        data: asset,
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 2. Get All Assets for User
  // -------------------------------
  static async getUserAssets(req, res) {
    try {
      const userId = req.user.id;
      const assets = await AssetService.getAssetsByUser(userId);

      return res.status(200).json({ success: true, data: assets });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 3. Get Single Asset by ID
  // -------------------------------
  static async getAssetById(req, res) {
    try {
      const assetId = req.params.id;
      const asset = await AssetService.getAssetById(assetId);

      return res.status(200).json({ success: true, data: asset });
    } catch (err) {
      return res.status(404).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 4. Update Asset Details
  // -------------------------------
  static async updateAsset(req, res) {
    try {
      const assetId = req.params.id;
      const updateData = req.body;

      const updatedAsset = await AssetService.updateAsset(assetId, updateData);

      return res.status(200).json({
        success: true,
        message: "Asset updated successfully",
        data: updatedAsset,
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 5. Delete / Remove Asset
  // -------------------------------
  static async deleteAsset(req, res) {
    try {
      const assetId = req.params.id;
      await AssetService.deleteAsset(assetId);

      return res.status(200).json({ success: true, message: "Asset deleted successfully" });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 6. Fetch Assets for Marketplace / Trading Page
  // -------------------------------
  static async getMarketplaceAssets(req, res) {
    try {
      const filters = req.query; // filter by type, status, etc.
      const assets = await AssetService.getMarketplaceAssets(filters);

      return res.status(200).json({ success: true, data: assets });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }

  // -------------------------------
  // 7. Change Asset Status (Admin Only)
  // -------------------------------
  static async changeAssetStatus(req, res) {
    try {
      const assetId = req.params.id;
      const { status, reason } = req.body;

      const updatedAsset = await AssetService.changeAssetStatus(assetId, status, reason);

      return res.status(200).json({
        success: true,
        message: `Asset status updated to ${status}`,
        data: updatedAsset,
      });
    } catch (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
  }
// -------------------------------
// 8. Save Draft
// -------------------------------
static async saveDraft(req, res) {
  try {
    const assetId = req.params.id;
    const userId = req.user.id;
    const draftData = req.body;

    const draft = await AssetService.saveDraft(assetId, userId, draftData);

    return res.status(200).json({
      success: true,
      message: "Draft saved successfully",
      data: draft,
    });
  } catch (err) {
    return res.status(400).json({ success: false, message: err.message });
  }
}

// -------------------------------
// 9. Approve Asset (Admin)
// -------------------------------
static async approveAsset(req, res) {
  try {
    const assetId = req.params.id;
    const adminId = req.user.id;

    const approvedAsset = await AssetService.changeAssetStatus(
      assetId, 
      "approved", 
      "Asset approved by admin"
    );

    return res.status(200).json({
      success: true,
      message: "Asset approved successfully",
      data: approvedAsset,
    });
  } catch (err) {
    return res.status(400).json({ success: false, message: err.message });
  }
}

// -------------------------------
// 10. Reject Asset (Admin)
// -------------------------------
static async rejectAsset(req, res) {
  try {
    const assetId = req.params.id;
    const { reason } = req.body;

    if (!reason) {
      return res.status(400).json({
        success: false,
        message: "Rejection reason is required"
      });
    }

    const rejectedAsset = await AssetService.changeAssetStatus(
      assetId, 
      "rejected", 
      reason
    );

    return res.status(200).json({
      success: true,
      message: "Asset rejected",
      data: rejectedAsset,
    });
  } catch (err) {
    return res.status(400).json({ success: false, message: err.message });
  }
}
}

export default AssetController;
