// ============================================
// controllers/token_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/token_service.dart';
import '../services/auth_service.dart';
import '../config/env.dart';
import '../repositories/token_repository.dart';
import '../models/token.dart';

class TokenController extends GetxController {
  final isLoading = false.obs;
  final userTokens = <TokenHolding>[].obs;
  final selectedToken = Rxn<Token>();
  final tokenBalance = 0.obs;
  final marketplaceTokens = <Token>[].obs;

  late final TokenService _tokenService;

  @override
  void onInit() {
    super.onInit();

    _tokenService = TokenService(
      tokenRepository: TokenRepository(
        baseUrl: Environment.baseUrl, // required
        getAuthToken: () => AuthService.cachedToken ?? '', // required
      ),
    );

    fetchUserTokens();
    fetchMarketplaceTokens();
  }

  Future<void> fetchUserTokens() async {
    try {
      isLoading.value = true;
      final tokens = await _tokenService.getUserTokens();
      userTokens.value = tokens;
    } catch (e) {
      _showError('Failed to fetch user tokens', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMarketplaceTokens() async {
    try {
      isLoading.value = true;
      final tokens = await _tokenService.getMarketplaceTokens();
      marketplaceTokens.value = tokens;
    } catch (e) {
      _showError('Failed to fetch marketplace tokens', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getTokenDetails(int tokenId) async {
    try {
      isLoading.value = true;
      final token = await _tokenService.getTokenById(tokenId);
      selectedToken.value = token;
    } catch (e) {
      _showError('Failed to fetch token details', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getTokenBalance(int tokenId) async {
    try {
      final balance = await _tokenService.getTokenBalance(tokenId);
      tokenBalance.value = balance;
    } catch (e) {
      debugPrint('Error fetching token balance: $e');
    }
  }

  Future<void> getTokensByAsset(int assetId) async {
    try {
      isLoading.value = true;
      final token = await _tokenService.getTokenByAssetId(assetId);
      selectedToken.value = token;
    } catch (e) {
      _showError('Failed to fetch asset tokens', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> tokenizeAsset(int assetId, int totalSupply) async {
    try {
      isLoading.value = true;
      final token = await _tokenService.tokenizeAsset(
        assetId: assetId,
        totalSupply: totalSupply,
      );

      if (token != null) {
        Get.snackbar(
          'Success',
          'Asset tokenized successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      }
      return false;
    } catch (e) {
      _showError('Failed to tokenize asset', e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<List<TokenHolding>> getTokenHistory(int tokenId) async {
    try {
      return await _tokenService.getTokenHistory(tokenId);
    } catch (e) {
      _showError('Failed to fetch token history', e);
      return [];
    }
  }

  double get totalTokenValue {
    return userTokens.fold(
      0.0,
      (sum, token) => sum + (token?.currentValue ?? 0.0),
    );
  }

  int get tokenCount => userTokens.length;

  void _showError(String message, dynamic error) {
    Get.snackbar(
      'Error',
      '$message: $error',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
}
