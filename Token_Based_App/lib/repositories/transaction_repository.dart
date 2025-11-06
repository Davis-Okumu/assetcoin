// ========================================
// repositories/transaction_repository.dart
// ========================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/transaction.dart';
import '../models/api_response.dart';

class TransactionRepository {
  final String baseUrl;
  final http.Client client;
  final String Function() getAuthToken;

  TransactionRepository({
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

  /// Create transaction (buy/sell tokens)
  Future<ApiResponse<Transaction>> createTransaction({
    required int tokenId,
    required int amount,
    required String type, // 'buy' or 'sell'
    int? toUserId, // for transfers
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/transactions'),
        headers: _headers,
        body: jsonEncode({
          'tokenId': tokenId,
          'amount': amount,
          'type': type,
          if (toUserId != null) 'toUserId': toUserId,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: Transaction.fromJson(data['data']),
          message: data['message'] ?? 'Transaction completed successfully',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Transaction failed',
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

  /// Get transaction by ID
  Future<ApiResponse<Transaction>> getTransactionById(int transactionId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/transactions/$transactionId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Transaction.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Transaction not found',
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

  /// Get user's transaction history
  Future<ApiResponse<List<Transaction>>> getMyTransactions({
    String? type, // 'sent', 'received', or null for all
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (type != null) queryParams['type'] = type;
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/transactions/my-transactions',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final transactions = (data['data'] as List)
            .map((json) => Transaction.fromJson(json))
            .toList();
        return ApiResponse.success(data: transactions);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch transactions',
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

  /// Get transactions by token
  Future<ApiResponse<List<Transaction>>> getTransactionsByToken(
    int tokenId, {
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/transactions/token/$tokenId',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final transactions = (data['data'] as List)
            .map((json) => Transaction.fromJson(json))
            .toList();
        return ApiResponse.success(data: transactions);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch transactions',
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

  /// Get transaction statistics
  Future<ApiResponse<Map<String, dynamic>>> getTransactionStats() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/transactions/stats'),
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

  /// Get transaction by hash
  Future<ApiResponse<Transaction>> getTransactionByHash(String txHash) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/transactions/hash/$txHash'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Transaction.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Transaction not found',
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
