// ============================================
// FILE: controllers/transaction_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/transaction_service.dart';
import '../services/block_service.dart';
import '../models/transaction.dart';

class TransactionController extends GetxController {
  final TransactionService _transactionService;
  final BlockService _blockService;

  // Observable variables
  final isLoading = false.obs;
  final transactions = <Transaction>[].obs;
  final filteredTransactions = <Transaction>[].obs;
  final selectedTransaction = Rxn<Transaction>();
  final pendingTransactions = <Map<String, dynamic>>[].obs;
  final filterType = 'all'.obs; // all, sent, received
  final statistics = Rxn<Map<String, dynamic>>();

  TransactionController({
    required TransactionService transactionService,
    required BlockService blockService,
  }) : _transactionService = transactionService,
       _blockService = blockService;

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
    fetchPendingTransactions();
  }

  // Fetch all transactions
  Future<void> fetchTransactions({
    String? type,
    int? limit,
    int? offset,
  }) async {
    try {
      isLoading.value = true;
      final response = await _transactionService.getMyTransactions(
        type: type,
        limit: limit,
        offset: offset,
      );

      if (response.isSuccess && response.data != null) {
        transactions.value = response.data!;
        filteredTransactions.value = response.data!;
      } else {
        Get.snackbar(
          'Error',
          response.message ?? 'Failed to fetch transactions',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch transactions: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch pending transactions
  Future<void> fetchPendingTransactions() async {
    try {
      final response = await _transactionService.getPendingTransactions();
      pendingTransactions.value = response;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load pending transactions: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // Get transaction by ID
  Future<void> getTransactionById(int transactionId) async {
    try {
      isLoading.value = true;
      final response = await _transactionService.getTransactionById(
        transactionId,
      );

      if (response.isSuccess) {
        selectedTransaction.value = response.data;
      } else {
        Get.snackbar(
          'Error',
          response.message ?? 'Failed to fetch transaction details',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch transaction details: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get transaction receipt
  Future<Map<String, dynamic>?> getTransactionReceipt(int transactionId) async {
    try {
      return await _transactionService.getTransactionReceipt(transactionId);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch transaction receipt: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return null;
    }
  }

  // Get transactions by token
  Future<void> getTransactionsByToken(
    int tokenId, {
    int? limit,
    int? offset,
  }) async {
    try {
      isLoading.value = true;
      final response = await _transactionService.getTransactionsByToken(
        tokenId,
        limit: limit,
        offset: offset,
      );

      if (response.isSuccess && response.data != null) {
        filteredTransactions.value = response.data!;
      } else {
        Get.snackbar(
          'Error',
          response.message ?? 'Failed to fetch token transactions',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch token transactions: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get transaction statistics
  Future<void> fetchStatistics() async {
    try {
      final response = await _transactionService.getStatistics();
      if (response.isSuccess && response.data != null) {
        statistics.value = response.data;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch statistics: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Filter transactions (sent / received / all)
  void filterTransactions(String type, int userId) {
    filterType.value = type;

    if (type == 'sent') {
      filteredTransactions.value = transactions
          .where((tx) => tx.fromUserId == userId)
          .toList();
    } else if (type == 'received') {
      filteredTransactions.value = transactions
          .where((tx) => tx.toUserId == userId)
          .toList();
    } else {
      filteredTransactions.value = transactions;
    }
  }

  // Buy tokens
  Future<void> buyTokens({required int tokenId, required int amount}) async {
    try {
      isLoading.value = true;
      final result = await _transactionService.buyTokens(
        tokenId: tokenId,
        amount: amount,
      );

      if (result.isSuccess && result.data != null) {
        Get.snackbar(
          'Success',
          'Tokens purchased successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await fetchTransactions();
        await fetchPendingTransactions();
      } else {
        Get.snackbar(
          'Error',
          result.message ?? 'Purchase failed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Purchase failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Sell tokens
  Future<void> sellTokens({required int tokenId, required int amount}) async {
    try {
      isLoading.value = true;
      final result = await _transactionService.sellTokens(
        tokenId: tokenId,
        amount: amount,
      );

      if (result.isSuccess && result.data != null) {
        Get.snackbar(
          'Success',
          'Tokens sold successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await fetchTransactions();
        await fetchPendingTransactions();
      } else {
        Get.snackbar(
          'Error',
          result.message ?? 'Sale failed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Sale failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Transfer tokens to another user
  Future<void> transferTokens({
    required int tokenId,
    required int toUserId,
    required int amount,
  }) async {
    try {
      isLoading.value = true;
      final result = await _transactionService.transferTokens(
        tokenId: tokenId,
        toUserId: toUserId,
        amount: amount,
      );

      if (result.isSuccess && result.data != null) {
        Get.snackbar(
          'Success',
          'Transaction created and pending block confirmation.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await fetchTransactions();
        await fetchPendingTransactions();
      } else {
        Get.snackbar(
          'Error',
          result.message ?? 'Transfer failed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Transfer failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Verify Transaction + Validate Block
  // Note: This method assumes verifyTransaction exists in TransactionRepository
  // If not, you'll need to add it to the service layer
  Future<bool> verifyTransaction(String txHash) async {
    try {
      isLoading.value = true;

      // You'll need to add this method to TransactionService
      // For now, this is a placeholder that shows the intended flow
      // final isValid = await _transactionService.verifyTransaction(txHash);

      // Placeholder implementation - replace with actual service call
      throw UnimplementedError(
        'verifyTransaction method needs to be implemented in TransactionService',
      );

      /* Intended implementation once service method is added:
      if (isValid) {
        await _blockService.validateChain();

        Get.snackbar(
          'Verified',
          'Transaction is confirmed and ledger is updated.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await fetchTransactions();
        await fetchPendingTransactions();
      } else {
        Get.snackbar(
          'Invalid',
          'Transaction validation failed.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }

      return isValid;
      */
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to verify transaction: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh all transaction data
  Future<void> refreshAll() async {
    await Future.wait([
      fetchTransactions(),
      fetchPendingTransactions(),
      fetchStatistics(),
    ]);
  }
}
