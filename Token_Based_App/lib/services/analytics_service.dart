// ============================================
// FILE: services/analytics_service.dart
// ============================================

import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseAnalyticsObserver _observer = FirebaseAnalyticsObserver(
    analytics: _analytics,
  );

  // Get observer for navigation
  static FirebaseAnalyticsObserver get observer => _observer;

  // Log screen view
  static Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenName,
    );
  }

  // Log login event
  static Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  // Log sign up event
  static Future<void> logSignUp(String method) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  // Log custom event
  static Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  // Log asset creation
  static Future<void> logAssetCreated(
    String assetType,
    double valuation,
  ) async {
    await _analytics.logEvent(
      name: 'asset_created',
      parameters: {'asset_type': assetType, 'valuation': valuation},
    );
  }

  // Log token purchase
  static Future<void> logTokenPurchase(
    String tokenId,
    int amount,
    double value,
  ) async {
    await _analytics.logEvent(
      name: 'token_purchase',
      parameters: {'token_id': tokenId, 'amount': amount, 'value': value},
    );
  }

  // Log token sale
  static Future<void> logTokenSale(
    String tokenId,
    int amount,
    double value,
  ) async {
    await _analytics.logEvent(
      name: 'token_sale',
      parameters: {'token_id': tokenId, 'amount': amount, 'value': value},
    );
  }

  // Log KYC submission
  static Future<void> logKycSubmission() async {
    await _analytics.logEvent(name: 'kyc_submitted');
  }

  // Log KYC approval
  static Future<void> logKycApproval() async {
    await _analytics.logEvent(name: 'kyc_approved');
  }

  // Log wallet transaction
  static Future<void> logWalletTransaction(String type, double amount) async {
    await _analytics.logEvent(
      name: 'wallet_transaction',
      parameters: {'transaction_type': type, 'amount': amount},
    );
  }

  // Log error
  static Future<void> logError(String errorMessage, String location) async {
    await _analytics.logEvent(
      name: 'error_occurred',
      parameters: {'error_message': errorMessage, 'location': location},
    );
  }

  // Set user ID
  static Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
  }

  // Set user property
  static Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await _analytics.setUserProperty(name: name, value: value);
  }

  // Log search
  static Future<void> logSearch(String searchTerm) async {
    await _analytics.logSearch(searchTerm: searchTerm);
  }

  // Log share event
  static Future<void> logShare(String contentType, String itemId) async {
    await _analytics.logShare(
      contentType: contentType,
      itemId: itemId,
      method: 'app',
    );
  }
}
