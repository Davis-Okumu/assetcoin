// ========================================
// repositories/token_repository.dart
// ========================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/token.dart';
import '../models/api_response.dart';

class TokenRepository {
  final String baseUrl;
  final http.Client client;
  final String Function() getAuthToken;

  TokenRepository({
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

  /// Get token by ID
  Future<ApiResponse<Token>> getTokenById(int tokenId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/tokens/$tokenId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Token.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Token not found',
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

  /// Get token by asset ID
  Future<ApiResponse<Token>> getTokenByAssetId(int assetId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/tokens/asset/$assetId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Token.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Token not found',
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

  /// Get user's token holdings
  Future<ApiResponse<List<TokenHolding>>> getMyTokenHoldings() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/tokens/my-holdings'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final holdings = (data['data'] as List)
            .map((json) => TokenHolding.fromJson(json))
            .toList();
        return ApiResponse.success(data: holdings);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch token holdings',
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

  /// Get all available tokens (marketplace)
  Future<ApiResponse<List<Token>>> getAllTokens({
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/tokens',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final tokens = (data['data'] as List)
            .map((json) => Token.fromJson(json))
            .toList();
        return ApiResponse.success(data: tokens);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch tokens',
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

  /// Get token transaction history
  Future<ApiResponse<List<TokenHolding>>> getTokenHistory(int tokenId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/tokens/$tokenId/history'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final history = (data['data'] as List)
            .map((json) => TokenHolding.fromJson(json))
            .toList();
        return ApiResponse.success(data: history);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch token history',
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

  /// Tokenize an asset (create a token for a given asset)
  Future<ApiResponse<Token>> tokenizeAsset({
    required int assetId,
    required Map<String, dynamic> tokenData,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/tokens/tokenize/$assetId'),
        headers: _headers,
        body: jsonEncode(tokenData),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Token.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to tokenize asset',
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
