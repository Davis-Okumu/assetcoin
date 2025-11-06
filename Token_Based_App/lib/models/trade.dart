// ============================================
// FILE: models/trade.dart
// ========================================
class Trade {
  final int? id;
  final int tokenId;
  final int sellerId;
  final int? buyerId;
  final int tokensAmount;
  final double pricePerToken;
  final TradeStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;

  Trade({
    this.id,
    required this.tokenId,
    required this.sellerId,
    this.buyerId,
    required this.tokensAmount,
    required this.pricePerToken,
    this.status = TradeStatus.active,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Trade.fromJson(Map<String, dynamic> json) {
    return Trade(
      id: json['id'] as int?,
      tokenId: json['tokenId'] as int,
      sellerId: json['sellerId'] as int,
      buyerId: json['buyerId'] as int?,
      tokensAmount: json['tokensAmount'] as int,
      pricePerToken: double.parse(json['pricePerToken'].toString()),
      status: TradeStatus.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'tokenId': tokenId,
      'sellerId': sellerId,
      'buyerId': buyerId,
      'tokensAmount': tokensAmount,
      'pricePerToken': pricePerToken,
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  Trade copyWith({
    int? id,
    int? tokenId,
    int? sellerId,
    int? buyerId,
    int? tokensAmount,
    double? pricePerToken,
    TradeStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return Trade(
      id: id ?? this.id,
      tokenId: tokenId ?? this.tokenId,
      sellerId: sellerId ?? this.sellerId,
      buyerId: buyerId ?? this.buyerId,
      tokensAmount: tokensAmount ?? this.tokensAmount,
      pricePerToken: pricePerToken ?? this.pricePerToken,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  double get totalPrice => tokensAmount * pricePerToken;

  String get formattedTotalPrice => 'KSh ${totalPrice.toStringAsFixed(2)}';

  String get formattedPricePerToken =>
      'KSh ${pricePerToken.toStringAsFixed(2)}';

  bool get isActive => status == TradeStatus.active;
  bool get isCompleted => status == TradeStatus.completed;
  bool get isCancelled => status == TradeStatus.cancelled;
  bool get isExpired => status == TradeStatus.expired;

  Trade complete(int buyerId) {
    return copyWith(
      buyerId: buyerId,
      status: TradeStatus.completed,
      completedAt: DateTime.now(),
    );
  }

  Trade cancel() {
    return copyWith(status: TradeStatus.cancelled, completedAt: DateTime.now());
  }

  Trade expire() {
    return copyWith(status: TradeStatus.expired, completedAt: DateTime.now());
  }

  @override
  String toString() =>
      'Trade(id: $id, tokens: $tokensAmount, price: $formattedPricePerToken)';
}

enum TradeStatus {
  active('active'),
  completed('completed'),
  cancelled('cancelled'),
  expired('expired');

  final String value;
  const TradeStatus(this.value);

  static TradeStatus fromString(String value) {
    return TradeStatus.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => TradeStatus.active,
    );
  }

  String get displayName {
    switch (this) {
      case TradeStatus.active:
        return 'Active';
      case TradeStatus.completed:
        return 'Completed';
      case TradeStatus.cancelled:
        return 'Cancelled';
      case TradeStatus.expired:
        return 'Expired';
    }
  }

  String get statusColor {
    switch (this) {
      case TradeStatus.active:
        return '#4CAF50'; // Green
      case TradeStatus.completed:
        return '#2196F3'; // Blue
      case TradeStatus.cancelled:
        return '#F44336'; // Red
      case TradeStatus.expired:
        return '#9E9E9E'; // Grey
    }
  }
}

/// Extended trade information with asset and user details
class TradeDetail {
  final Trade trade;
  final String assetTitle;
  final String assetType;
  final String sellerName;
  final String? buyerName;
  final String tokenUuid;

  TradeDetail({
    required this.trade,
    required this.assetTitle,
    required this.assetType,
    required this.sellerName,
    this.buyerName,
    required this.tokenUuid,
  });

  factory TradeDetail.fromJson(Map<String, dynamic> json) {
    return TradeDetail(
      trade: Trade.fromJson(json['trade'] as Map<String, dynamic>),
      assetTitle: json['assetTitle'] as String,
      assetType: json['assetType'] as String,
      sellerName: json['sellerName'] as String,
      buyerName: json['buyerName'] as String?,
      tokenUuid: json['tokenUuid'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trade': trade.toJson(),
      'assetTitle': assetTitle,
      'assetType': assetType,
      'sellerName': sellerName,
      'buyerName': buyerName,
      'tokenUuid': tokenUuid,
    };
  }

  String get displayTitle => '$assetTitle ($assetType)';

  String get displayDescription {
    if (trade.isCompleted && buyerName != null) {
      return '$buyerName bought ${trade.tokensAmount} tokens from $sellerName';
    }
    return '$sellerName is selling ${trade.tokensAmount} tokens';
  }
}

/// Marketplace listing for buy/sell orders
class MarketplaceListing {
  final int tokenId;
  final String tokenUuid;
  final String assetTitle;
  final String assetType;
  final double? assetValuation;
  final int totalSupply;
  final int availableTokens;
  final List<Trade> activeTrades;
  final double? lowestPrice;
  final double? highestPrice;
  final double? averagePrice;

  MarketplaceListing({
    required this.tokenId,
    required this.tokenUuid,
    required this.assetTitle,
    required this.assetType,
    this.assetValuation,
    required this.totalSupply,
    required this.availableTokens,
    required this.activeTrades,
    this.lowestPrice,
    this.highestPrice,
    this.averagePrice,
  });

  factory MarketplaceListing.fromJson(Map<String, dynamic> json) {
    return MarketplaceListing(
      tokenId: json['tokenId'] as int,
      tokenUuid: json['tokenUuid'] as String,
      assetTitle: json['assetTitle'] as String,
      assetType: json['assetType'] as String,
      assetValuation: json['assetValuation'] != null
          ? double.parse(json['assetValuation'].toString())
          : null,
      totalSupply: json['totalSupply'] as int,
      availableTokens: json['availableTokens'] as int,
      activeTrades: (json['activeTrades'] as List<dynamic>)
          .map((e) => Trade.fromJson(e as Map<String, dynamic>))
          .toList(),
      lowestPrice: json['lowestPrice'] != null
          ? double.parse(json['lowestPrice'].toString())
          : null,
      highestPrice: json['highestPrice'] != null
          ? double.parse(json['highestPrice'].toString())
          : null,
      averagePrice: json['averagePrice'] != null
          ? double.parse(json['averagePrice'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tokenId': tokenId,
      'tokenUuid': tokenUuid,
      'assetTitle': assetTitle,
      'assetType': assetType,
      'assetValuation': assetValuation,
      'totalSupply': totalSupply,
      'availableTokens': availableTokens,
      'activeTrades': activeTrades.map((e) => e.toJson()).toList(),
      'lowestPrice': lowestPrice,
      'highestPrice': highestPrice,
      'averagePrice': averagePrice,
    };
  }

  bool get hasActiveTrades => activeTrades.isNotEmpty;

  int get totalActiveTokensForSale =>
      activeTrades.fold(0, (sum, trade) => sum + trade.tokensAmount);

  double get tokenizationPercentage {
    if (totalSupply == 0) return 0.0;
    return (availableTokens / totalSupply) * 100;
  }

  String get priceRange {
    if (lowestPrice == null || highestPrice == null) return 'N/A';
    if (lowestPrice == highestPrice) {
      return 'KSh ${lowestPrice!.toStringAsFixed(2)}';
    }
    return 'KSh ${lowestPrice!.toStringAsFixed(2)} - ${highestPrice!.toStringAsFixed(2)}';
  }

  String get formattedAveragePrice {
    if (averagePrice == null) return 'N/A';
    return 'KSh ${averagePrice!.toStringAsFixed(2)}';
  }

  String get formattedValuation {
    if (assetValuation == null) return 'N/A';
    return 'KSh ${assetValuation!.toStringAsFixed(2)}';
  }
}

/// Trade history item for user's trading activity
class TradeHistory {
  final Trade trade;
  final String assetTitle;
  final bool isBuyer;
  final bool isSeller;

  TradeHistory({
    required this.trade,
    required this.assetTitle,
    required this.isBuyer,
    required this.isSeller,
  });

  factory TradeHistory.fromJson(Map<String, dynamic> json) {
    return TradeHistory(
      trade: Trade.fromJson(json['trade'] as Map<String, dynamic>),
      assetTitle: json['assetTitle'] as String,
      isBuyer: json['isBuyer'] as bool,
      isSeller: json['isSeller'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trade': trade.toJson(),
      'assetTitle': assetTitle,
      'isBuyer': isBuyer,
      'isSeller': isSeller,
    };
  }

  String get tradeType {
    if (isBuyer) return 'Buy';
    if (isSeller) return 'Sell';
    return 'Unknown';
  }

  String get displayDescription {
    final type = isBuyer ? 'Bought' : 'Sold';
    return '$type ${trade.tokensAmount} tokens of $assetTitle for ${trade.formattedTotalPrice}';
  }

  String get icon {
    if (isBuyer) return '📥'; // Incoming
    if (isSeller) return '📤'; // Outgoing
    return '🔄';
  }
}

/// Trade order request model
class TradeOrderRequest {
  final int tokenId;
  final int tokensAmount;
  final double pricePerToken;
  final TradeOrderType orderType;

  TradeOrderRequest({
    required this.tokenId,
    required this.tokensAmount,
    required this.pricePerToken,
    required this.orderType,
  });

  Map<String, dynamic> toJson() {
    return {
      'tokenId': tokenId,
      'tokensAmount': tokensAmount,
      'pricePerToken': pricePerToken,
      'orderType': orderType.value,
    };
  }

  double get totalPrice => tokensAmount * pricePerToken;

  String get formattedTotalPrice => 'KSh ${totalPrice.toStringAsFixed(2)}';
}

enum TradeOrderType {
  buy('buy'),
  sell('sell');

  final String value;
  const TradeOrderType(this.value);

  static TradeOrderType fromString(String value) {
    return TradeOrderType.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => TradeOrderType.buy,
    );
  }
}

/// Trade statistics for analytics
class TradeStatistics {
  final int totalTrades;
  final int completedTrades;
  final int activeTrades;
  final int cancelledTrades;
  final double totalVolume;
  final double averageTradeSize;
  final DateTime? lastTradeTime;

  TradeStatistics({
    required this.totalTrades,
    required this.completedTrades,
    required this.activeTrades,
    required this.cancelledTrades,
    required this.totalVolume,
    required this.averageTradeSize,
    this.lastTradeTime,
  });

  factory TradeStatistics.fromJson(Map<String, dynamic> json) {
    return TradeStatistics(
      totalTrades: json['totalTrades'] as int,
      completedTrades: json['completedTrades'] as int,
      activeTrades: json['activeTrades'] as int,
      cancelledTrades: json['cancelledTrades'] as int,
      totalVolume: double.parse(json['totalVolume'].toString()),
      averageTradeSize: double.parse(json['averageTradeSize'].toString()),
      lastTradeTime: json['lastTradeTime'] != null
          ? DateTime.parse(json['lastTradeTime'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalTrades': totalTrades,
      'completedTrades': completedTrades,
      'activeTrades': activeTrades,
      'cancelledTrades': cancelledTrades,
      'totalVolume': totalVolume,
      'averageTradeSize': averageTradeSize,
      'lastTradeTime': lastTradeTime?.toIso8601String(),
    };
  }

  double get completionRate {
    if (totalTrades == 0) return 0.0;
    return (completedTrades / totalTrades) * 100;
  }

  String get formattedTotalVolume => 'KSh ${totalVolume.toStringAsFixed(2)}';

  String get formattedAverageTradeSize =>
      'KSh ${averageTradeSize.toStringAsFixed(2)}';
}
