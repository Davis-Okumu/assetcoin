// ============================================
// FILE: controllers/trading_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/transaction_service.dart';
import '../services/analytics_service.dart';
import '../services/token_service.dart';
import '../services/biometric_service.dart';
import '../models/transaction.dart';
import '../models/token.dart';

class TradingController extends GetxController {
  final TransactionService _transactionService;
  final TokenService _tokenService;

  // Observable variables
  final isLoading = false.obs;
  final marketplaceTokens = <Token>[].obs;
  final filteredTokens = <Token>[].obs;
  final tradingHistory = <Transaction>[].obs;
  final activeOrders = <Map<String, dynamic>>[].obs;
  final selectedToken = Rxn<Token>();
  final marketStats = Rxn<Map<String, dynamic>>();
  final searchQuery = ''.obs;
  final selectedAssetType = 'all'.obs;

  // Text controllers
  final amountController = TextEditingController();
  final priceController = TextEditingController();

  TradingController({
    required TransactionService transactionService,
    required TokenService tokenService,
  }) : _transactionService = transactionService,
       _tokenService = tokenService;

  @override
  void onInit() {
    super.onInit();
    fetchMarketplaceTokens();
    fetchTradingHistory();
    fetchMarketStats();
  }

  @override
  void onClose() {
    amountController.dispose();
    priceController.dispose();
    super.onClose();
  }

  // -------------------------------
  // Fetch marketplace tokens
  // -------------------------------
  Future<void> fetchMarketplaceTokens() async {
    try {
      isLoading.value = true;
      final tokens = await _tokenService.getMarketplaceTokens();
      marketplaceTokens.value = tokens;
      filteredTokens.value = List.from(tokens);
    } catch (e) {
      _showError('Failed to fetch marketplace: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // -------------------------------
  // Buy tokens
  // -------------------------------
  Future<bool> buyTokens(int tokenId, int amount) async {
    if (amount <= 0) return _showError('Please enter a valid amount');

    try {
      isLoading.value = true;

      final authenticated = await BiometricService.authenticateForTransaction();
      if (!authenticated) {
        return _showError('Biometric authentication required');
      }

      final result = await _transactionService.buyTokens(
        tokenId: tokenId,
        amount: amount,
      );

      if (!result.success) {
        return _showError(result.message ?? 'Purchase failed');
      }

      final token = _findTokenById(tokenId);
      final price = token?.currentValue ?? 0.0;

      await AnalyticsService.logTokenPurchase(
        tokenId.toString(),
        amount,
        price * amount,
      );

      Get.snackbar(
        'Success',
        'Tokens purchased successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      await fetchTradingHistory();
      amountController.clear();
      return true;
    } catch (e) {
      return _showError('Purchase failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // -------------------------------
  // Sell tokens
  // -------------------------------
  Future<bool> sellTokens(int tokenId, int amount) async {
    if (amount <= 0) return _showError('Please enter a valid amount');

    try {
      isLoading.value = true;

      final authenticated = await BiometricService.authenticateForTransaction();
      if (!authenticated) {
        return _showError('Biometric authentication required');
      }

      final result = await _transactionService.sellTokens(
        tokenId: tokenId,
        amount: amount,
      );

      if (!result.success) {
        return _showError(result.message ?? 'Sale failed');
      }

      final token = _findTokenById(tokenId);
      final price = token?.currentValue ?? 0.0;

      await AnalyticsService.logTokenSale(
        tokenId.toString(),
        amount,
        price * amount,
      );

      Get.snackbar(
        'Success',
        'Tokens sold successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      await fetchTradingHistory();
      amountController.clear();
      return true;
    } catch (e) {
      return _showError('Sale failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // -------------------------------
  // Fetch trading history
  // -------------------------------
  Future<void> fetchTradingHistory() async {
    try {
      final response = await _transactionService.getMyTransactions(limit: 50);
      if (response.success && response.data != null) {
        tradingHistory.value = response.data!; // Added null assertion
      }
    } catch (e) {
      debugPrint('Error fetching trading history: $e');
    }
  }

  // -------------------------------
  // Fetch market stats
  // -------------------------------
  Future<void> fetchMarketStats() async {
    try {
      final response = await _transactionService.getStatistics();
      if (response.success && response.data != null) {
        marketStats.value = response.data;
      }
    } catch (e) {
      debugPrint('Error fetching market stats: $e');
    }
  }

  // -------------------------------
  // Helper methods
  // -------------------------------

  // Helper to find token by ID (replaces firstWhereOrNull)
  Token? _findTokenById(int tokenId) {
    for (final token in marketplaceTokens) {
      if (token.id == tokenId) {
        return token;
      }
    }
    return null;
  }

  bool _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    return false;
  }
}
