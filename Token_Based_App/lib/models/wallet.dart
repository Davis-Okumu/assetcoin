// ============================================
// FILE: models/wallet.dart
// ========================================

class Wallet {
  final int? id;
  final int userId;
  final double fiatBalance;
  final DateTime createdAt;
  final DateTime updatedAt;

  Wallet({
    this.id,
    required this.userId,
    this.fiatBalance = 0.0,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as int?,
      userId: json['userId'] as int,
      fiatBalance: json['fiatBalance'] != null
          ? double.parse(json['fiatBalance'].toString())
          : 0.0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'fiatBalance': fiatBalance,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Wallet copyWith({
    int? id,
    int? userId,
    double? fiatBalance,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fiatBalance: fiatBalance ?? this.fiatBalance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Wallet addBalance(double amount) {
    return copyWith(
      fiatBalance: fiatBalance + amount,
      updatedAt: DateTime.now(),
    );
  }

  Wallet subtractBalance(double amount) {
    return copyWith(
      fiatBalance: fiatBalance - amount,
      updatedAt: DateTime.now(),
    );
  }

  bool canAfford(double amount) => fiatBalance >= amount;

  String get formattedBalance => 'KSh ${fiatBalance.toStringAsFixed(2)}';
}

class WalletTransaction {
  final int? id;
  final int walletId;
  final WalletTransactionType type;
  final double amount;
  final double balanceBefore;
  final double balanceAfter;
  final String? reference;
  final String? description;
  final DateTime createdAt;

  WalletTransaction({
    this.id,
    required this.walletId,
    required this.type,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    this.reference,
    this.description,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as int?,
      walletId: json['walletId'] as int,
      type: WalletTransactionType.fromString(json['type'] as String),
      amount: double.parse(json['amount'].toString()),
      balanceBefore: double.parse(json['balanceBefore'].toString()),
      balanceAfter: double.parse(json['balanceAfter'].toString()),
      reference: json['reference'] as String?,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'walletId': walletId,
      'type': type.value,
      'amount': amount,
      'balanceBefore': balanceBefore,
      'balanceAfter': balanceAfter,
      'reference': reference,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  bool get isCredit =>
      type == WalletTransactionType.deposit ||
      type == WalletTransactionType.tokenSale;

  bool get isDebit =>
      type == WalletTransactionType.withdrawal ||
      type == WalletTransactionType.tokenPurchase;

  String get formattedAmount {
    final prefix = isCredit ? '+' : '-';
    return '$prefix KSh ${amount.toStringAsFixed(2)}';
  }
}

enum WalletTransactionType {
  deposit('deposit'),
  withdrawal('withdrawal'),
  tokenPurchase('token_purchase'),
  tokenSale('token_sale'),
  refund('refund'),
  fee('fee');

  final String value;
  const WalletTransactionType(this.value);

  static WalletTransactionType fromString(String value) {
    return WalletTransactionType.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => WalletTransactionType.deposit,
    );
  }

  String get displayName {
    switch (this) {
      case WalletTransactionType.deposit:
        return 'Deposit';
      case WalletTransactionType.withdrawal:
        return 'Withdrawal';
      case WalletTransactionType.tokenPurchase:
        return 'Token Purchase';
      case WalletTransactionType.tokenSale:
        return 'Token Sale';
      case WalletTransactionType.refund:
        return 'Refund';
      case WalletTransactionType.fee:
        return 'Fee';
    }
  }
}

class WalletSummary {
  final Wallet wallet;
  final List<WalletTokenHolding> tokenHoldings;
  final double totalAssetValue;

  WalletSummary({
    required this.wallet,
    required this.tokenHoldings,
    required this.totalAssetValue,
  });

  factory WalletSummary.fromJson(Map<String, dynamic> json) {
    return WalletSummary(
      wallet: Wallet.fromJson(json['wallet'] as Map<String, dynamic>),
      tokenHoldings: (json['tokenHoldings'] as List<dynamic>)
          .map((e) => WalletTokenHolding.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalAssetValue: double.parse(json['totalAssetValue'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wallet': wallet.toJson(),
      'tokenHoldings': tokenHoldings.map((e) => e.toJson()).toList(),
      'totalAssetValue': totalAssetValue,
    };
  }

  double get totalValue => wallet.fiatBalance + totalAssetValue;

  String get formattedTotalValue => 'KSh ${totalValue.toStringAsFixed(2)}';
}

class WalletTokenHolding {
  final int tokenId;
  final String tokenUuid;
  final int amount;
  final String assetTitle;
  final double? currentValue;

  WalletTokenHolding({
    required this.tokenId,
    required this.tokenUuid,
    required this.amount,
    required this.assetTitle,
    this.currentValue,
  });

  factory WalletTokenHolding.fromJson(Map<String, dynamic> json) {
    return WalletTokenHolding(
      tokenId: json['tokenId'] as int,
      tokenUuid: json['tokenUuid'] as String,
      amount: json['amount'] as int,
      assetTitle: json['assetTitle'] as String,
      currentValue: json['currentValue'] != null
          ? double.parse(json['currentValue'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tokenId': tokenId,
      'tokenUuid': tokenUuid,
      'amount': amount,
      'assetTitle': assetTitle,
      'currentValue': currentValue,
    };
  }

  double get totalValue => (currentValue ?? 0) * amount;
}
