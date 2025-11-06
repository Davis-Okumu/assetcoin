// ========================================
// services/asset_service.dart
// ========================================

import '../repositories/asset_repository.dart';
import '../models/api_response.dart';
import '../models/asset.dart';

class AssetService {
  final AssetRepository _assetRepository;

  AssetService({required AssetRepository assetRepository})
    : _assetRepository = assetRepository;

  /// Create a new asset
  Future<ApiResponse<Asset>> createAsset({
    required String title,
    required String description,
    required String type,
    required double valuation,
    List<String>? imageUrls,
    List<String>? documentUrls,
  }) async {
    // Validation
    if (title.trim().isEmpty) {
      return ApiResponse.failure(
        message: 'Asset title is required',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Title cannot be empty',
        ),
      );
    }

    if (valuation <= 0) {
      return ApiResponse.failure(
        message: 'Asset valuation must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid valuation',
        ),
      );
    }

    final validTypes = ['land', 'livestock', 'produce', 'vehicle', 'other'];
    if (!validTypes.contains(type)) {
      return ApiResponse.failure(
        message: 'Invalid asset type',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Type must be one of: ${validTypes.join(", ")}',
        ),
      );
    }

    return await _assetRepository.createAsset(
      title: title,
      description: description,
      type: type,
      valuation: valuation,
      imageUrls: imageUrls,
      documentUrls: documentUrls,
    );
  }

  /// Get asset by ID
  Future<ApiResponse<Asset>> getAssetById(int assetId) async {
    return await _assetRepository.getAssetById(assetId);
  }

  /// Get user's assets
  Future<ApiResponse<List<Asset>>> getMyAssets({
    String? status,
    String? type,
  }) async {
    return await _assetRepository.getMyAssets(status: status, type: type);
  }

  /// Get tokenized assets for marketplace
  Future<ApiResponse<List<Asset>>> getTokenizedAssets({
    String? type,
    String? search,
    int? limit,
    int? offset,
  }) async {
    return await _assetRepository.getTokenizedAssets(
      type: type,
      search: search,
      limit: limit,
      offset: offset,
    );
  }

  /// Update asset
  Future<ApiResponse<Asset>> updateAsset({
    required int assetId,
    String? title,
    String? description,
    double? valuation,
  }) async {
    if (valuation != null && valuation <= 0) {
      return ApiResponse.failure(
        message: 'Asset valuation must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid valuation',
        ),
      );
    }

    return await _assetRepository.updateAsset(
      assetId: assetId,
      title: title,
      description: description,
      valuation: valuation,
    );
  }

  /// Delete asset
  Future<ApiResponse<void>> deleteAsset(int assetId) async {
    return await _assetRepository.deleteAsset(assetId);
  }

  /// Get assets by status
  Future<ApiResponse<List<Asset>>> getAssetsByStatus(String status) async {
    return await _assetRepository.getMyAssets(status: status);
  }

  /// Search assets
  Future<ApiResponse<List<Asset>>> searchAssets(String query) async {
    return await _assetRepository.getTokenizedAssets(search: query);
  }
}
