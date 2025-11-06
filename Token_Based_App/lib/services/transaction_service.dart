// ========================================
// services/transaction_service.dart
// ========================================

import '../repositories/transaction_repository.dart';
import '../models/api_response.dart';
import '../models/transaction.dart';

class TransactionService {
  final TransactionRepository _transactionRepository;

  TransactionService({required TransactionRepository transactionRepository})
    : _transactionRepository = transactionRepository;

  /// Buy tokens
  Future<ApiResponse<Transaction>> buyTokens({
    required int tokenId,
    required int amount,
  }) async {
    if (amount <= 0) {
      return ApiResponse.failure(
        message: 'Amount must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid amount',
        ),
      );
    }

    return await _transactionRepository.createTransaction(
      tokenId: tokenId,
      amount: amount,
      type: 'buy',
    );
  }

  /// Sell tokens
  Future<ApiResponse<Transaction>> sellTokens({
    required int tokenId,
    required int amount,
  }) async {
    if (amount <= 0) {
      return ApiResponse.failure(
        message: 'Amount must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid amount',
        ),
      );
    }

    return await _transactionRepository.createTransaction(
      tokenId: tokenId,
      amount: amount,
      type: 'sell',
    );
  }

  /// Transfer tokens to another user
  Future<ApiResponse<Transaction>> transferTokens({
    required int tokenId,
    required int amount,
    required int toUserId,
  }) async {
    if (amount <= 0) {
      return ApiResponse.failure(
        message: 'Amount must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid amount',
        ),
      );
    }

    return await _transactionRepository.createTransaction(
      tokenId: tokenId,
      amount: amount,
      type: 'transfer',
      toUserId: toUserId,
    );
  }

  /// Get transaction by ID
  Future<ApiResponse<Transaction>> getTransactionById(int transactionId) async {
    return await _transactionRepository.getTransactionById(transactionId);
  }

  /// Get transaction receipt (null-safe)
  Future<Map<String, dynamic>?> getTransactionReceipt(int transactionId) async {
    try {
      final response = await _transactionRepository.getTransactionById(
        transactionId,
      );
      return response.data?.toJson(); // ✅ null-safe
    } catch (_) {
      return null;
    }
  }

  /// Get pending transactions (null-safe and type-safe)
  Future<List<Map<String, dynamic>>> getPendingTransactions() async {
    try {
      final response = await _transactionRepository.getMyTransactions(
        type: 'pending',
      );
      if (response.isSuccess && response.data != null) {
        return response.data!
            .map(
              (tx) => (tx as Transaction?)?.toJson() ?? {},
            ) // ✅ cast to Transaction
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  /// Get user's transaction history
  Future<ApiResponse<List<Transaction>>> getMyTransactions({
    String? type,
    int? limit,
    int? offset,
  }) async {
    return await _transactionRepository.getMyTransactions(
      type: type,
      limit: limit,
      offset: offset,
    );
  }

  /// Get transactions by token
  Future<ApiResponse<List<Transaction>>> getTransactionsByToken(
    int tokenId, {
    int? limit,
    int? offset,
  }) async {
    return await _transactionRepository.getTransactionsByToken(
      tokenId,
      limit: limit,
      offset: offset,
    );
  }

  /// Get transaction statistics
  Future<ApiResponse<Map<String, dynamic>>> getStatistics() async {
    return await _transactionRepository.getTransactionStats();
  }
}
