// ============================================================================
// FILE: services/trading_service.dart
// ============================================================================

import 'package:asset_coin/models/api_response.dart';
import 'package:asset_coin/models/trade.dart';

/// Service for handling all trading operations including buying, selling,
/// and managing trade orders in the token marketplace.
class TradingService {
  final String _baseUrl;
  final Map<String, String> _headers;

  TradingService({required String baseUrl, required String authToken})
    : _baseUrl = baseUrl,
      _headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      };

  /// Get all active trades in the marketplace
  Future<ApiResponse<List<Trade>>> getActiveTrades({
    int? limit,
    int? offset,
    String? sortBy,
    String? order = 'desc',
  }) async {
    try {
      final queryParams = <String, String>{
        'status': 'active',
        if (limit != null) 'limit': limit.toString(),
        if (offset != null) 'offset': offset.toString(),
        if (sortBy != null) 'sortBy': sortBy,
        'order': order!,
      };

      // Mock implementation - replace with actual API call
      await Future.delayed(const Duration(milliseconds: 500));

      // Simulate API response
      final mockTrades = [
        Trade(
          id: 1,
          tokenId: 101,
          sellerId: 1001,
          tokensAmount: 100,
          pricePerToken: 50.0,
          status: TradeStatus.active,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        Trade(
          id: 2,
          tokenId: 102,
          sellerId: 1002,
          tokensAmount: 200,
          pricePerToken: 75.0,
          status: TradeStatus.active,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ];

      return ApiResponse.success(
        data: mockTrades,
        message: 'Active trades fetched successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to fetch active trades: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get trades for a specific token
  Future<ApiResponse<List<Trade>>> getTradesByToken(
    int tokenId, {
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, String>{
        'tokenId': tokenId.toString(),
        if (limit != null) 'limit': limit.toString(),
        if (offset != null) 'offset': offset.toString(),
      };

      // Mock implementation
      await Future.delayed(const Duration(milliseconds: 300));

      final mockTrades = [
        Trade(
          id: 1,
          tokenId: tokenId,
          sellerId: 1001,
          tokensAmount: 100,
          pricePerToken: 50.0,
          status: TradeStatus.active,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ];

      return ApiResponse.success(
        data: mockTrades,
        message: 'Token trades fetched successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to fetch token trades: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get user's trading history
  Future<ApiResponse<List<TradeHistory>>> getUserTradeHistory({
    int? limit,
    int? offset,
    String? type, // 'buy', 'sell', or null for all
  }) async {
    try {
      final queryParams = <String, String>{
        if (limit != null) 'limit': limit.toString(),
        if (offset != null) 'offset': offset.toString(),
        if (type != null) 'type': type,
      };

      // Mock implementation
      await Future.delayed(const Duration(milliseconds: 400));

      final mockHistory = [
        TradeHistory(
          trade: Trade(
            id: 1,
            tokenId: 101,
            sellerId: 1001,
            buyerId: 2001, // Current user
            tokensAmount: 50,
            pricePerToken: 45.0,
            status: TradeStatus.completed,
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
            completedAt: DateTime.now().subtract(const Duration(hours: 23)),
          ),
          assetTitle: 'Commercial Building - Nairobi CBD',
          isBuyer: true,
          isSeller: false,
        ),
        TradeHistory(
          trade: Trade(
            id: 2,
            tokenId: 102,
            sellerId: 2001, // Current user
            buyerId: 1002,
            tokensAmount: 25,
            pricePerToken: 60.0,
            status: TradeStatus.completed,
            createdAt: DateTime.now().subtract(const Duration(days: 3)),
            completedAt: DateTime.now().subtract(const Duration(days: 2)),
          ),
          assetTitle: 'Agricultural Land - Rift Valley',
          isBuyer: false,
          isSeller: true,
        ),
      ];

      return ApiResponse.success(
        data: mockHistory,
        message: 'Trade history fetched successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to fetch trade history: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Create a new sell order
  Future<ApiResponse<Trade>> createSellOrder({
    required int tokenId,
    required int tokensAmount,
    required double pricePerToken,
  }) async {
    try {
      // Validate input
      if (tokensAmount <= 0) {
        return ApiResponse.failure(
          message: 'Token amount must be greater than zero',
          error: ApiError(
            code: ApiErrorCodes.validationError,
            message: 'Invalid token amount',
          ),
        );
      }

      if (pricePerToken <= 0) {
        return ApiResponse.failure(
          message: 'Price per token must be greater than zero',
          error: ApiError(
            code: ApiErrorCodes.validationError,
            message: 'Invalid price',
          ),
        );
      }

      final request = TradeOrderRequest(
        tokenId: tokenId,
        tokensAmount: tokensAmount,
        pricePerToken: pricePerToken,
        orderType: TradeOrderType.sell,
      );

      // Mock implementation
      await Future.delayed(const Duration(seconds: 1));

      final newTrade = Trade(
        id: DateTime.now().millisecondsSinceEpoch,
        tokenId: tokenId,
        sellerId: 2001, // Current user ID from auth
        tokensAmount: tokensAmount,
        pricePerToken: pricePerToken,
        status: TradeStatus.active,
        createdAt: DateTime.now(),
      );

      return ApiResponse.success(
        data: newTrade,
        message: 'Sell order created successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to create sell order: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Execute a buy order
  Future<ApiResponse<Trade>> executeBuyOrder(int tradeId) async {
    try {
      // Mock implementation
      await Future.delayed(const Duration(seconds: 2));

      // Simulate successful purchase
      final updatedTrade = Trade(
        id: tradeId,
        tokenId: 101,
        sellerId: 1001,
        buyerId: 2001, // Current user
        tokensAmount: 100,
        pricePerToken: 50.0,
        status: TradeStatus.completed,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        completedAt: DateTime.now(),
      );

      return ApiResponse.success(
        data: updatedTrade,
        message: 'Buy order executed successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to execute buy order: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Cancel a trade order
  Future<ApiResponse<Trade>> cancelTradeOrder(int tradeId) async {
    try {
      // Mock implementation
      await Future.delayed(const Duration(seconds: 1));

      final cancelledTrade = Trade(
        id: tradeId,
        tokenId: 101,
        sellerId: 1001,
        tokensAmount: 100,
        pricePerToken: 50.0,
        status: TradeStatus.cancelled,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        completedAt: DateTime.now(),
      );

      return ApiResponse.success(
        data: cancelledTrade,
        message: 'Trade order cancelled successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to cancel trade order: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get marketplace listings with aggregated data
  Future<ApiResponse<List<MarketplaceListing>>> getMarketplaceListings({
    int? limit,
    int? offset,
    String? searchQuery,
    String? assetType,
  }) async {
    try {
      final queryParams = <String, String>{
        if (limit != null) 'limit': limit.toString(),
        if (offset != null) 'offset': offset.toString(),
        if (searchQuery != null) 'search': searchQuery,
        if (assetType != null) 'assetType': assetType,
      };

      // Mock implementation
      await Future.delayed(const Duration(milliseconds: 600));

      final mockListings = [
        MarketplaceListing(
          tokenId: 101,
          tokenUuid: 'token-001',
          assetTitle: 'Commercial Building - Nairobi CBD',
          assetType: 'Commercial',
          assetValuation: 50000000.0,
          totalSupply: 10000,
          availableTokens: 2500,
          activeTrades: [
            Trade(
              id: 1,
              tokenId: 101,
              sellerId: 1001,
              tokensAmount: 100,
              pricePerToken: 50.0,
              status: TradeStatus.active,
              createdAt: DateTime.now().subtract(const Duration(hours: 2)),
            ),
            Trade(
              id: 2,
              tokenId: 101,
              sellerId: 1002,
              tokensAmount: 200,
              pricePerToken: 52.0,
              status: TradeStatus.active,
              createdAt: DateTime.now().subtract(const Duration(hours: 1)),
            ),
          ],
          lowestPrice: 50.0,
          highestPrice: 52.0,
          averagePrice: 51.0,
        ),
        MarketplaceListing(
          tokenId: 102,
          tokenUuid: 'token-002',
          assetTitle: 'Agricultural Land - Rift Valley',
          assetType: 'Agricultural',
          assetValuation: 20000000.0,
          totalSupply: 5000,
          availableTokens: 1200,
          activeTrades: [
            Trade(
              id: 3,
              tokenId: 102,
              sellerId: 1003,
              tokensAmount: 150,
              pricePerToken: 40.0,
              status: TradeStatus.active,
              createdAt: DateTime.now().subtract(const Duration(hours: 3)),
            ),
          ],
          lowestPrice: 40.0,
          highestPrice: 40.0,
          averagePrice: 40.0,
        ),
      ];

      return ApiResponse.success(
        data: mockListings,
        message: 'Marketplace listings fetched successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to fetch marketplace listings: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get trade statistics for analytics
  Future<ApiResponse<TradeStatistics>> getTradeStatistics() async {
    try {
      // Mock implementation
      await Future.delayed(const Duration(milliseconds: 400));

      final statistics = TradeStatistics(
        totalTrades: 150,
        completedTrades: 120,
        activeTrades: 25,
        cancelledTrades: 5,
        totalVolume: 450000.0,
        averageTradeSize: 3000.0,
        lastTradeTime: DateTime.now().subtract(const Duration(hours: 2)),
      );

      return ApiResponse.success(
        data: statistics,
        message: 'Trade statistics fetched successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to fetch trade statistics: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Get detailed trade information
  Future<ApiResponse<TradeDetail>> getTradeDetail(int tradeId) async {
    try {
      // Mock implementation
      await Future.delayed(const Duration(milliseconds: 300));

      final tradeDetail = TradeDetail(
        trade: Trade(
          id: tradeId,
          tokenId: 101,
          sellerId: 1001,
          buyerId: 2001,
          tokensAmount: 100,
          pricePerToken: 50.0,
          status: TradeStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          completedAt: DateTime.now().subtract(const Duration(hours: 23)),
        ),
        assetTitle: 'Commercial Building - Nairobi CBD',
        assetType: 'Commercial',
        sellerName: 'John Smith',
        buyerName: 'Jane Doe',
        tokenUuid: 'token-001',
      );

      return ApiResponse.success(
        data: tradeDetail,
        message: 'Trade details fetched successfully',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: 'Failed to fetch trade details: $e',
        error: ApiError(
          code: ApiErrorCodes.networkError,
          message: e.toString(),
        ),
      );
    }
  }

  /// Check if user has sufficient balance for a trade
  Future<bool> hasSufficientBalance(double requiredAmount) async {
    try {
      // This would typically check the user's wallet balance
      // For now, return true for demonstration
      await Future.delayed(const Duration(milliseconds: 100));
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Validate trade parameters before execution
  ApiResponse<bool> validateTradeParameters({
    required int tokensAmount,
    required double pricePerToken,
    required double availableBalance,
  }) {
    if (tokensAmount <= 0) {
      return ApiResponse.failure(
        message: 'Token amount must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid token amount',
        ),
      );
    }

    if (pricePerToken <= 0) {
      return ApiResponse.failure(
        message: 'Price per token must be greater than zero',
        error: ApiError(
          code: ApiErrorCodes.validationError,
          message: 'Invalid price',
        ),
      );
    }

    final totalCost = tokensAmount * pricePerToken;
    if (totalCost > availableBalance) {
      return ApiResponse.failure(
        message: 'Insufficient balance for this trade',
        error: ApiError(
          code: ApiErrorCodes.insufficientBalance,
          message: 'Insufficient funds',
        ),
      );
    }

    return ApiResponse.success(
      data: true,
      message: 'Trade parameters are valid',
    );
  }
}
