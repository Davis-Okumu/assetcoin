// ============================================
// FILE: models/transaction.dart
// ============================================

class Transaction {
  final int? id;
  final int tokenId;
  final int? fromUserId;
  final int toUserId;
  final int amount;
  final DateTime timestamp;
  final String txHash;
  final String status; // ✅ Added status field

  Transaction({
    this.id,
    required this.tokenId,
    this.fromUserId,
    required this.toUserId,
    required this.amount,
    DateTime? timestamp,
    required this.txHash,
    this.status = 'pending', // default status
  }) : timestamp = timestamp ?? DateTime.now();

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int?,
      tokenId: json['tokenId'] as int,
      fromUserId: json['fromUserId'] as int?,
      toUserId: json['toUserId'] as int,
      amount: json['amount'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      txHash: json['txHash'] as String,
      status: json['status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'tokenId': tokenId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'txHash': txHash,
      'status': status,
    };
  }

  Transaction copyWith({
    int? id,
    int? tokenId,
    int? fromUserId,
    int? toUserId,
    int? amount,
    DateTime? timestamp,
    String? txHash,
    String? status,
  }) {
    return Transaction(
      id: id ?? this.id,
      tokenId: tokenId ?? this.tokenId,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      amount: amount ?? this.amount,
      timestamp: timestamp ?? this.timestamp,
      txHash: txHash ?? this.txHash,
      status: status ?? this.status,
    );
  }

  bool get isMint => fromUserId == null;
  bool get isTransfer => fromUserId != null;

  TransactionType get type =>
      isMint ? TransactionType.mint : TransactionType.transfer;

  @override
  String toString() =>
      'Transaction(id: $id, hash: ${txHash.substring(0, 8)}..., amount: $amount, status: $status)';
}

enum TransactionType {
  mint('mint'),
  transfer('transfer'),
  burn('burn');

  final String value;
  const TransactionType(this.value);

  static TransactionType fromString(String value) {
    return TransactionType.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => TransactionType.transfer,
    );
  }

  String get displayName {
    switch (this) {
      case TransactionType.mint:
        return 'Minted';
      case TransactionType.transfer:
        return 'Transferred';
      case TransactionType.burn:
        return 'Burned';
    }
  }
}

class TransactionDetail {
  final Transaction transaction;
  final String? fromUserName;
  final String toUserName;
  final String? assetTitle;

  TransactionDetail({
    required this.transaction,
    this.fromUserName,
    required this.toUserName,
    this.assetTitle,
  });

  factory TransactionDetail.fromJson(Map<String, dynamic> json) {
    return TransactionDetail(
      transaction: Transaction.fromJson(
        json['transaction'] as Map<String, dynamic>,
      ),
      fromUserName: json['fromUserName'] as String?,
      toUserName: json['toUserName'] as String,
      assetTitle: json['assetTitle'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transaction': transaction.toJson(),
      'fromUserName': fromUserName,
      'toUserName': toUserName,
      'assetTitle': assetTitle,
    };
  }

  String get displayDescription {
    if (transaction.isMint) {
      return 'Minted $assetTitle tokens to $toUserName';
    }
    return '$fromUserName transferred tokens to $toUserName';
  }
}
