// ========================================
// repositories/asset_repository.dart
// ========================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/asset.dart';
import '../models/api_response.dart';

class AssetRepository {
  final String baseUrl;
  final http.Client client;
  final String Function() getAuthToken;

  AssetRepository({
    required this.baseUrl,
    required this.getAuthToken,
    http.Client? client,
  }) : client = client ?? http.Client();

  Map<String, String> get _headers {
    final token = getAuthToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Create a new asset
  Future<ApiResponse<Asset>> createAsset({
    required String title,
    required String description,
    required String type,
    required double valuation,
    List<String>? imageUrls,
    List<String>? documentUrls,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/assets'),
        headers: _headers,
        body: jsonEncode({
          'title': title,
          'description': description,
          'type': type,
          'valuation': valuation,
          'imageUrls': imageUrls,
          'documentUrls': documentUrls,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: Asset.fromJson(data['data']),
          message: data['message'] ?? 'Asset created successfully',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to create asset',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get asset by ID
  Future<ApiResponse<Asset>> getAssetById(int assetId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/assets/$assetId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Asset.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Asset not found',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get user's assets
  Future<ApiResponse<List<Asset>>> getMyAssets({
    String? status,
    String? type,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (type != null) queryParams['type'] = type;

      final uri = Uri.parse(
        '$baseUrl/assets/my-assets',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final assets = (data['data'] as List)
            .map((json) => Asset.fromJson(json))
            .toList();
        return ApiResponse.success(data: assets);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch assets',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get tokenized assets (marketplace)
  Future<ApiResponse<List<Asset>>> getTokenizedAssets({
    String? type,
    String? search,
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (type != null) queryParams['type'] = type;
      if (search != null) queryParams['search'] = search;
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/assets/tokenized',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final assets = (data['data'] as List)
            .map((json) => Asset.fromJson(json))
            .toList();
        return ApiResponse.success(data: assets);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch tokenized assets',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Update asset
  Future<ApiResponse<Asset>> updateAsset({
    required int assetId,
    String? title,
    String? description,
    double? valuation,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (valuation != null) body['valuation'] = valuation;

      final response = await client.put(
        Uri.parse('$baseUrl/assets/$assetId'),
        headers: _headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: Asset.fromJson(data['data']),
          message: data['message'] ?? 'Asset updated successfully',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to update asset',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Delete asset
  Future<ApiResponse<void>> deleteAsset(int assetId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/assets/$assetId'),
        headers: _headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};
        return ApiResponse.success(
          message: data['message'] ?? 'Asset deleted successfully',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to delete asset',
          error: error['error'] != null
              ? ApiError.fromJson(error['error'])
              : null,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Network error: ${e.toString()}',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  void dispose() {
    client.close();
  }
}
