// ========================================
// services/wallet_service.dart
// ========================================

import '../repositories/wallet_repository.dart';
import '../models/api_response.dart';
import '../models/wallet.dart';

class WalletService {
  final WalletRepository _walletRepository;

  WalletService({required WalletRepository walletRepository})
    : _walletRepository = walletRepository;

  /// Get wallet details
  Future<ApiResponse<Wallet>> getWallet() async {
    return await _walletRepository.getWallet();
  }

  /// Get wallet summary (fiat + token value)
  Future<ApiResponse<WalletSummary>> getWalletSummary() async {
    try {
      // Call repository
      final response = await _walletRepository.getWalletSummary();

      if (response.success && response.data != null) {
        // Ensure data is WalletSummary
        final walletSummary = response.data is WalletSummary
            ? response.data as WalletSummary
            : WalletSummary.fromJson(response.data as Map<String, dynamic>);

        return ApiResponse.success(
          data: walletSummary,
          message: response.message ?? '', // <-- provide default
        );
      } else {
        return ApiResponse.failure(
          message:
              response.message ??
              'Failed to fetch wallet summary', // <-- default
          error: response.error,
        );
      }
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to fetch wallet summary: ${e.toString()}',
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
    if (amount <= 0) {
      return ApiResponse.failure(
        message: 'Deposit amount must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid amount',
        ),
      );
    }

    return await _walletRepository.depositFunds(
      amount: amount,
      paymentMethod: paymentMethod,
      reference: reference,
    );
  }

  /// Withdraw funds from wallet
  Future<ApiResponse<Wallet>> withdrawFunds({
    required double amount,
    required String withdrawalMethod,
    required String accountDetails,
  }) async {
    if (amount <= 0) {
      return ApiResponse.failure(
        message: 'Withdrawal amount must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid amount',
        ),
      );
    }

    if (accountDetails.trim().isEmpty) {
      return ApiResponse.failure(
        message: 'Account details are required',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid account details',
        ),
      );
    }

    return await _walletRepository.withdrawFunds(
      amount: amount,
      withdrawalMethod: withdrawalMethod,
      accountDetails: accountDetails,
    );
  }

  /// Get transaction history
  Future<ApiResponse<List<WalletTransaction>>> getTransactionHistory({
    String? type,
    int? limit,
    int? offset,
  }) async {
    return await _walletRepository.getTransactionHistory(
      type: type,
      limit: limit,
      offset: offset,
    );
  }

  /// Check if user has sufficient balance
  Future<bool> hasSufficientBalance(double requiredAmount) async {
    final response = await getWallet();
    if (response.success && response.data != null) {
      return response.data!.fiatBalance >= requiredAmount;
    }
    return false;
  }

  /// Format currency
  String formatCurrency(double amount, {String symbol = 'KSH'}) {
    return '$symbol ${amount.toStringAsFixed(2)}';
  }
}

/// -------------------------
/// WalletSummary Model
/// -------------------------
class WalletSummary {
  final double totalValue;
  final List<Map<String, dynamic>> tokenBalances;

  WalletSummary({required this.totalValue, required this.tokenBalances});

  factory WalletSummary.fromJson(Map<String, dynamic> json) {
    return WalletSummary(
      totalValue: (json['totalValue'] ?? 0.0).toDouble(),
      tokenBalances: List<Map<String, dynamic>>.from(
        json['tokenBalances'] ?? [],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'totalValue': totalValue, 'tokenBalances': tokenBalances};
  }
}
