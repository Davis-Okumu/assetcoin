// ========================================
// repositories/block_repository.dart
// ========================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/block.dart';
import '../models/api_response.dart';

class BlockRepository {
  final String baseUrl;
  final http.Client client;
  final String Function() getAuthToken;

  BlockRepository({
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

  /// Get block by ID
  Future<ApiResponse<Block>> getBlockById(int blockId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/blocks/$blockId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Block.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Block not found',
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

  /// Get all blocks (blockchain ledger)
  Future<ApiResponse<List<Block>>> getAllBlocks({
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/blocks',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final blocks = (data['data'] as List)
            .map((json) => Block.fromJson(json))
            .toList();
        return ApiResponse.success(data: blocks);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch blocks',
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

  /// Get latest block
  Future<ApiResponse<Block>> getLatestBlock() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/blocks/latest'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Block.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch latest block',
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

  /// Verify blockchain integrity
  Future<ApiResponse<Map<String, dynamic>>> verifyBlockchain() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/blocks/verify'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: data['data'],
          message: data['message'] ?? 'Blockchain verified',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Verification failed',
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

  /// Get blockchain statistics
  Future<ApiResponse<Map<String, dynamic>>> getBlockchainStats() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/blocks/stats'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: data['data']);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch statistics',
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
