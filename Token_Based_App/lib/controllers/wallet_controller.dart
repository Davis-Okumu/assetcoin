// ============================================
// FILE: controllers/wallet_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/wallet_service.dart';
import '../services/analytics_service.dart';
import '../services/cache_service.dart';

class WalletController extends GetxController {
  final WalletService _walletService;

  WalletController(this._walletService);

  // Observable values
  final isLoading = false.obs;
  final wallet = Rxn<Map<String, dynamic>>();
  final fiatBalance = 0.0.obs;
  final tokenBalance = <Map<String, dynamic>>[].obs;
  final totalAssetValue = 0.0.obs;
  final transactions = <Map<String, dynamic>>[].obs;

  // Input controller
  final amountController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchWallet();
    fetchTransactionHistory();
  }

  @override
  void onClose() {
    amountController.dispose();
    super.onClose();
  }

  // Fetch wallet & summary
  Future<void> fetchWallet() async {
    try {
      isLoading.value = true;

      // Load from cache first
      final cached = await CacheService.getCachedWalletData();
      if (cached != null) {
        wallet.value = cached;
        fiatBalance.value = cached['fiatBalance']?.toDouble() ?? 0.0;
      }

      // Fetch actual wallet
      final result = await _walletService.getWallet();
      if (result.isSuccess && result.data != null) {
        final data = result.data!;
        wallet.value = data.toJson();
        fiatBalance.value = data.fiatBalance;
        await CacheService.cacheWalletData(data.toJson());
      }

      // Fetch wallet summary (token values)
      final summary = await _walletService.getWalletSummary();
      if (summary.isSuccess && summary.data != null) {
        totalAssetValue.value = summary.data!.totalValue;
        tokenBalance.value = summary.data!.tokenBalances;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch wallet',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Deposit Fiat
  Future<bool> depositFiat(double amount) async {
    if (amount <= 0) {
      Get.snackbar('Invalid', 'Enter a valid amount');
      return false;
    }

    isLoading.value = true;
    try {
      final result = await _walletService.depositFunds(
        amount: amount,
        paymentMethod: 'mpesa',
      );

      if (!result.isSuccess) {
        throw Exception(result.message ?? 'Deposit failed');
      }

      await AnalyticsService.logWalletTransaction('deposit', amount);
      await fetchWallet();
      amountController.clear();

      Get.snackbar(
        'Success',
        'Deposit Completed!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Deposit Failed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Withdraw Fiat
  Future<bool> withdrawFiat(double amount, String account) async {
    if (amount <= 0) {
      Get.snackbar('Invalid', 'Enter a valid amount');
      return false;
    }

    if (amount > fiatBalance.value) {
      Get.snackbar(
        'Error',
        'Insufficient Balance',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    isLoading.value = true;
    try {
      final result = await _walletService.withdrawFunds(
        amount: amount,
        withdrawalMethod: 'mpesa',
        accountDetails: account,
      );

      if (!result.isSuccess) {
        throw Exception(result.message ?? 'Withdrawal failed');
      }

      await AnalyticsService.logWalletTransaction('withdraw', amount);
      await fetchWallet();
      amountController.clear();

      Get.snackbar(
        'Success',
        'Withdrawal Completed!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Withdrawal Failed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch Wallet Transaction History
  Future<void> fetchTransactionHistory() async {
    try {
      final result = await _walletService.getTransactionHistory();
      if (result.isSuccess && result.data != null) {
        transactions.value = result.data!.map((tx) => tx.toJson()).toList();
      }
    } catch (e) {
      debugPrint('Error fetching history: $e');
    }
  }

  // Formatting helpers for UI
  String get formattedFiatBalance =>
      'KES ${fiatBalance.value.toStringAsFixed(2)}';
  String get formattedTotalValue =>
      'KES ${totalAssetValue.value.toStringAsFixed(2)}';
}
