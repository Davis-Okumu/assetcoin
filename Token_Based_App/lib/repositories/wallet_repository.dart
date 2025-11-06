// ========================================
// repositories/wallet_repository.dart
// ========================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wallet.dart';
import '../models/api_response.dart';

class WalletRepository {
  final String baseUrl;
  final http.Client client;
  final String Function() getAuthToken;

  WalletRepository({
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

  /// Get wallet details
  Future<ApiResponse<Wallet>> getWallet() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/wallet'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: Wallet.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch wallet',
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

  /// Get wallet summary (fiat + token value)
  Future<ApiResponse<WalletSummary>> getWalletSummary() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/wallet/summary'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data: WalletSummary.fromJson(data['data']));
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch wallet summary',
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

  /// Deposit funds to wallet
  Future<ApiResponse<Wallet>> depositFunds({
    required double amount,
    required String paymentMethod,
    String? reference,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/wallet/deposit'),
        headers: _headers,
        body: jsonEncode({
          'amount': amount,
          'paymentMethod': paymentMethod,
          if (reference != null) 'reference': reference,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: Wallet.fromJson(data['data']),
          message: data['message'] ?? 'Deposit successful',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Deposit failed',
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

  /// Withdraw funds from wallet
  Future<ApiResponse<Wallet>> withdrawFunds({
    required double amount,
    required String withdrawalMethod,
    required String accountDetails,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/wallet/withdraw'),
        headers: _headers,
        body: jsonEncode({
          'amount': amount,
          'withdrawalMethod': withdrawalMethod,
          'accountDetails': accountDetails,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return ApiResponse.success(
          data: Wallet.fromJson(data['data']),
          message: data['message'] ?? 'Withdrawal initiated',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Withdrawal failed',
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

  /// Get wallet transaction history
  Future<ApiResponse<List<WalletTransaction>>> getTransactionHistory({
    String? type, // 'deposit', 'withdrawal', or null for all
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (type != null) queryParams['type'] = type;
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();

      final uri = Uri.parse(
        '$baseUrl/wallet/transactions',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final transactions = (data['data'] as List)
            .map((json) => WalletTransaction.fromJson(json))
            .toList();
        return ApiResponse.success(data: transactions);
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse.failure(
          message: error['message'] ?? 'Failed to fetch transaction history',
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
