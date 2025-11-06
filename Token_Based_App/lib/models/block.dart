// ============================================
// FILE: models/block.dart
// ========================================

import 'dart:convert';
import 'package:crypto/crypto.dart';

class Block {
  final int? id;
  final int transactionId;
  final String transactionHash; // new property
  final String previousHash;
  final String currentHash;
  final DateTime timestamp;

  Block({
    this.id,
    required this.transactionId,
    required this.transactionHash,
    required this.previousHash,
    required this.currentHash,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory Block.fromJson(Map<String, dynamic> json) {
    return Block(
      id: json['id'] as int?,
      transactionId: json['transaction_id'] as int,
      transactionHash: json['transaction_hash'] as String,
      previousHash: json['previous_hash'] as String,
      currentHash: json['current_hash'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'transaction_id': transactionId,
      'transaction_hash': transactionHash,
      'previous_hash': previousHash,
      'current_hash': currentHash,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  Block copyWith({
    int? id,
    int? transactionId,
    String? transactionHash,
    String? previousHash,
    String? currentHash,
    DateTime? timestamp,
  }) {
    return Block(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      transactionHash: transactionHash ?? this.transactionHash,
      previousHash: previousHash ?? this.previousHash,
      currentHash: currentHash ?? this.currentHash,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  static String calculateHash({
    required int transactionId,
    required String previousHash,
    required DateTime timestamp,
    String? nonce,
  }) {
    final data =
        '$transactionId|$previousHash|${timestamp.toIso8601String()}|${nonce ?? ''}';
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  bool verifyHash() {
    final calculatedHash = calculateHash(
      transactionId: transactionId,
      previousHash: previousHash,
      timestamp: timestamp,
    );
    return calculatedHash == currentHash;
  }

  @override
  String toString() =>
      'Block(id: $id, txId: $transactionId, txHash: ${transactionHash.substring(0, 8)}..., hash: ${currentHash.substring(0, 8)}...)';
}

class GenesisBlock extends Block {
  GenesisBlock()
    : super(
        transactionId: 0,
        transactionHash: '0' * 64,
        previousHash: '0' * 64,
        currentHash: Block.calculateHash(
          transactionId: 0,
          previousHash: '0' * 64,
          timestamp: DateTime.now(),
        ),
      );
}

class BlockchainValidator {
  static bool verifyChain(List<Block> blocks) {
    if (blocks.isEmpty) return true;

    for (int i = 1; i < blocks.length; i++) {
      final currentBlock = blocks[i];
      final previousBlock = blocks[i - 1];

      if (!currentBlock.verifyHash()) return false;

      if (currentBlock.previousHash != previousBlock.currentHash) return false;
    }

    return true;
  }

  static ChainStats getChainStats(List<Block> blocks) {
    if (blocks.isEmpty) {
      return ChainStats(
        totalBlocks: 0,
        isValid: true,
        firstBlockTime: null,
        lastBlockTime: null,
      );
    }

    return ChainStats(
      totalBlocks: blocks.length,
      isValid: verifyChain(blocks),
      firstBlockTime: blocks.first.timestamp,
      lastBlockTime: blocks.last.timestamp,
    );
  }
}

class ChainStats {
  final int totalBlocks;
  final bool isValid;
  final DateTime? firstBlockTime;
  final DateTime? lastBlockTime;

  ChainStats({
    required this.totalBlocks,
    required this.isValid,
    this.firstBlockTime,
    this.lastBlockTime,
  });

  Duration? get chainAge {
    if (firstBlockTime == null || lastBlockTime == null) return null;
    return lastBlockTime!.difference(firstBlockTime!);
  }
}
