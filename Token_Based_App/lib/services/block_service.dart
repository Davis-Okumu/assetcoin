// ============================================
// FILE: services/block_service.dart
// ============================================

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'api_service.dart';

class BlockService {
  // Generate transaction hash
  static String generateTransactionHash({
    required String tokenId,
    required int fromUserId,
    required int toUserId,
    required int amount,
    required DateTime timestamp,
  }) {
    final data =
        '$tokenId-$fromUserId-$toUserId-$amount-${timestamp.toIso8601String()}';
    final bytes = utf8.encode(data);
    return sha256.convert(bytes).toString();
  }

  // Generate block hash
  static String generateBlockHash({
    required int transactionId,
    required String previousHash,
    required String txHash,
    required DateTime timestamp,
  }) {
    final data =
        '$transactionId-$previousHash-$txHash-${timestamp.toIso8601String()}';
    final bytes = utf8.encode(data);
    return sha256.convert(bytes).toString();
  }

  // Verify block chain
  static Future<bool> verifyBlockChain() async {
    final response = await ApiService.get('/blocks/verify');
    return response['valid'] ?? false;
  }

  // Get block by transaction ID
  static Future<Map<String, dynamic>> getBlockByTransaction(
    int transactionId,
  ) async {
    final response = await ApiService.get('/blocks/transaction/$transactionId');
    return response['block'];
  }

  // Get all blocks
  static Future<List<Map<String, dynamic>>> getAllBlocks() async {
    final response = await ApiService.get('/blocks');
    return List<Map<String, dynamic>>.from(response['blocks'] ?? []);
  }

  // Get latest block
  static Future<Map<String, dynamic>> getLatestBlock() async {
    final response = await ApiService.get('/blocks/latest');
    return response['block'];
  }

  // Validate transaction hash
  static bool validateTransactionHash(String txHash) {
    final hashRegex = RegExp(r'^[a-f0-9]{64}$');
    return hashRegex.hasMatch(txHash);
  }

  // Get block count
  static Future<int> getBlockCount() async {
    final response = await ApiService.get('/blocks/count');
    return response['count'] ?? 0;
  }

  // Get block by hash
  static Future<Map<String, dynamic>> getBlockByHash(String hash) async {
    final response = await ApiService.get('/blocks/hash/$hash');
    return response['block'];
  }
}
