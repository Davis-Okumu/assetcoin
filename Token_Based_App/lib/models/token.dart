// ============================================
// FILE: models/token.dart
// ============================================

class Token {
  final int? id;
  final int assetId;
  final String tokenId;
  final int totalSupply;
  final double assetValuation; // Added for valuation calculations
  final DateTime createdAt;

  Token({
    this.id,
    required this.assetId,
    required this.tokenId,
    required this.totalSupply,
    this.assetValuation = 0.0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// ✅ Getter for current value per token
  double get currentValue {
    if (totalSupply == 0) return 0.0;
    return assetValuation / totalSupply;
  }

  factory Token.fromJson(Map<String, dynamic> json) {
    return Token(
      id: json['id'] as int?,
      assetId: json['assetId'] as int,
      tokenId: json['tokenId'] as String,
      totalSupply: json['totalSupply'] as int,
      assetValuation: (json['assetValuation'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'assetId': assetId,
      'tokenId': tokenId,
      'totalSupply': totalSupply,
      'assetValuation': assetValuation,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Token copyWith({
    int? id,
    int? assetId,
    String? tokenId,
    int? totalSupply,
    double? assetValuation,
    DateTime? createdAt,
  }) {
    return Token(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      tokenId: tokenId ?? this.tokenId,
      totalSupply: totalSupply ?? this.totalSupply,
      assetValuation: assetValuation ?? this.assetValuation,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'Token(id: $id, tokenId: $tokenId, supply: $totalSupply, valuation: $assetValuation, currentValue: $currentValue)';
}

class TokenHolding {
  final int userId;
  final int tokenId;
  final String tokenUuid;
  final int amount;
  final int assetId;
  final String? assetTitle;
  final DateTime lastUpdated;

  // For calculating current value
  final double assetValuation;
  final int totalSupply;

  TokenHolding({
    required this.userId,
    required this.tokenId,
    required this.tokenUuid,
    required this.amount,
    required this.assetId,
    this.assetTitle,
    this.assetValuation = 0.0,
    this.totalSupply = 1, // default 1 to avoid division by zero
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  factory TokenHolding.fromJson(Map<String, dynamic> json) {
    return TokenHolding(
      userId: json['userId'] as int,
      tokenId: json['tokenId'] as int,
      tokenUuid: json['tokenUuid'] as String,
      amount: json['amount'] as int,
      assetId: json['assetId'] as int,
      assetTitle: json['assetTitle'] as String?,
      assetValuation: (json['assetValuation'] as num?)?.toDouble() ?? 0.0,
      totalSupply: json['totalSupply'] as int? ?? 1,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'tokenId': tokenId,
      'tokenUuid': tokenUuid,
      'amount': amount,
      'assetId': assetId,
      'assetTitle': assetTitle,
      'assetValuation': assetValuation,
      'totalSupply': totalSupply,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // Calculate user's share percentage of the total supply
  double calculatePercentage() {
    if (totalSupply == 0) return 0.0;
    return (amount / totalSupply) * 100;
  }

  // ✅ Getter for current value of this holding
  double get currentValue {
    if (totalSupply == 0) return 0.0;
    return (assetValuation / totalSupply) * amount;
  }
}
