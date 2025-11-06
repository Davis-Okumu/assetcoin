// ========================================
// services/token_service.dart
// ========================================

import '../repositories/token_repository.dart';
import '../models/token.dart';

class TokenService {
  final TokenRepository _tokenRepository;

  TokenService({required TokenRepository tokenRepository})
    : _tokenRepository = tokenRepository;

  /// Get token by ID
  Future<Token?> getTokenById(int tokenId) async {
    final response = await _tokenRepository.getTokenById(tokenId);
    return response.data; // returns Token? from ApiResponse<Token>
  }

  /// Get token by asset ID
  Future<Token?> getTokenByAssetId(int assetId) async {
    final response = await _tokenRepository.getTokenByAssetId(assetId);
    return response.data; // returns Token?
  }

  /// Get user's token holdings
  Future<List<TokenHolding>> getUserTokens() async {
    final response = await _tokenRepository.getMyTokenHoldings();
    return response.data ?? [];
  }

  /// Get all marketplace tokens
  Future<List<Token>> getMarketplaceTokens() async {
    final response = await _tokenRepository.getAllTokens();
    return response.data ?? [];
  }

  /// Get token transaction history
  Future<List<TokenHolding>> getTokenHistory(int tokenId) async {
    final response = await _tokenRepository.getTokenHistory(tokenId);
    return response.data ?? [];
  }

  /// Tokenize asset
  Future<Token?> tokenizeAsset({
    required int assetId,
    required int totalSupply,
  }) async {
    // Prepare tokenData to match repository API
    final tokenData = {'totalSupply': totalSupply};

    final response = await _tokenRepository.tokenizeAsset(
      assetId: assetId,
      tokenData: tokenData,
    );

    return response.data;
  }

  /// Get token balance (totalSupply)
  Future<int> getTokenBalance(int tokenId) async {
    final token = await getTokenById(tokenId);
    return token?.totalSupply ?? 0;
  }
}
