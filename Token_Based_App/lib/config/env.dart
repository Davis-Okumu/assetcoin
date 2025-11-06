// ============================================================================
// FILE: config/env.dart
// ============================================================================
// Environment configuration for API URLs and backend endpoints

/// Environment Configuration
///
/// Manages different environments (development, staging, production)
/// and their respective API endpoints and configuration values.
class Environment {
  // Prevent instantiation
  Environment._();

  // ============================================================================
  // ENVIRONMENT TYPES
  // ============================================================================

  static const String dev = 'development';
  static const String staging = 'staging';
  static const String prod = 'production';

  // ============================================================================
  // CURRENT ENVIRONMENT
  // ============================================================================
  // Change this to switch between environments
  static const String current = dev; // Change to 'staging' or 'prod' as needed

  // ============================================================================
  // API BASE URLS
  // ============================================================================

  static const Map<String, String> _baseUrls = {
    dev: 'http://localhost:3000/api',
    staging: 'https://staging-api.yourapp.com/api',
    prod: 'https://api.yourapp.com/api',
  };

  /// Get the current base URL based on environment
  static String get baseUrl => _baseUrls[current]!;

  // ============================================================================
  // API ENDPOINTS - Authentication
  // ============================================================================

  static String get loginEndpoint => '$baseUrl/auth/login';
  static String get signupEndpoint => '$baseUrl/auth/signup';
  static String get verifyOtpEndpoint => '$baseUrl/auth/verify-otp';
  static String get resendOtpEndpoint => '$baseUrl/auth/resend-otp';
  static String get forgotPasswordEndpoint => '$baseUrl/auth/forgot-password';
  static String get resetPasswordEndpoint => '$baseUrl/auth/reset-password';
  static String get changePasswordEndpoint => '$baseUrl/auth/change-password';
  static String get logoutEndpoint => '$baseUrl/auth/logout';
  static String get refreshTokenEndpoint => '$baseUrl/auth/refresh-token';

  // ============================================================================
  // API ENDPOINTS - User Management
  // ============================================================================

  static String get getUserEndpoint => '$baseUrl/users/me';
  static String get updateUserEndpoint => '$baseUrl/users/me';
  static String get deleteUserEndpoint => '$baseUrl/users/me';
  static String get uploadProfilePictureEndpoint =>
      '$baseUrl/users/profile-picture';
  static String get getUsersEndpoint => '$baseUrl/users'; // Admin only

  // ============================================================================
  // API ENDPOINTS - KYC
  // ============================================================================

  static String get submitKycEndpoint => '$baseUrl/kyc/submit';
  static String get getKycStatusEndpoint => '$baseUrl/kyc/status';
  static String get uploadKycDocumentEndpoint => '$baseUrl/kyc/upload-document';
  static String get getKycLogsEndpoint => '$baseUrl/kyc/logs';
  static String get adminKycListEndpoint => '$baseUrl/admin/kyc/list'; // Admin
  static String get adminKycApproveEndpoint =>
      '$baseUrl/admin/kyc/approve'; // Admin
  static String get adminKycRejectEndpoint =>
      '$baseUrl/admin/kyc/reject'; // Admin

  // ============================================================================
  // API ENDPOINTS - Assets
  // ============================================================================

  static String get getAssetsEndpoint => '$baseUrl/assets';
  static String get createAssetEndpoint => '$baseUrl/assets';
  static String getAssetDetailEndpoint(int assetId) =>
      '$baseUrl/assets/$assetId';
  static String updateAssetEndpoint(int assetId) => '$baseUrl/assets/$assetId';
  static String deleteAssetEndpoint(int assetId) => '$baseUrl/assets/$assetId';
  static String uploadAssetImageEndpoint(int assetId) =>
      '$baseUrl/assets/$assetId/images';
  static String get adminAssetsEndpoint => '$baseUrl/admin/assets'; // Admin
  static String adminApproveAssetEndpoint(int assetId) =>
      '$baseUrl/admin/assets/$assetId/approve';
  static String adminRejectAssetEndpoint(int assetId) =>
      '$baseUrl/admin/assets/$assetId/reject';

  // ============================================================================
  // API ENDPOINTS - Tokens
  // ============================================================================

  static String get getTokensEndpoint => '$baseUrl/tokens';
  static String getTokenDetailEndpoint(int tokenId) =>
      '$baseUrl/tokens/$tokenId';
  static String createTokenEndpoint(int assetId) =>
      '$baseUrl/assets/$assetId/tokenize';
  static String get getMyTokensEndpoint => '$baseUrl/tokens/my-tokens';
  static String transferTokenEndpoint(int tokenId) =>
      '$baseUrl/tokens/$tokenId/transfer';

  // ============================================================================
  // API ENDPOINTS - Wallet
  // ============================================================================

  static String get getWalletEndpoint => '$baseUrl/wallet';
  static String get depositEndpoint => '$baseUrl/wallet/deposit';
  static String get withdrawEndpoint => '$baseUrl/wallet/withdraw';
  static String get getWalletBalanceEndpoint => '$baseUrl/wallet/balance';
  static String get getWalletHistoryEndpoint => '$baseUrl/wallet/history';

  // ============================================================================
  // API ENDPOINTS - Transactions
  // ============================================================================

  static String get getTransactionsEndpoint => '$baseUrl/transactions';
  static String getTransactionDetailEndpoint(int txId) =>
      '$baseUrl/transactions/$txId';
  static String get getMyTransactionsEndpoint =>
      '$baseUrl/transactions/my-transactions';
  static String get createTransactionEndpoint => '$baseUrl/transactions';

  // ============================================================================
  // API ENDPOINTS - Trading
  // ============================================================================

  static String get getMarketplaceEndpoint => '$baseUrl/trading/marketplace';
  static String get buyTokenEndpoint => '$baseUrl/trading/buy';
  static String get sellTokenEndpoint => '$baseUrl/trading/sell';
  static String get getOrderHistoryEndpoint => '$baseUrl/trading/orders';
  static String getOrderDetailEndpoint(int orderId) =>
      '$baseUrl/trading/orders/$orderId';
  static String cancelOrderEndpoint(int orderId) =>
      '$baseUrl/trading/orders/$orderId/cancel';

  // ============================================================================
  // API ENDPOINTS - Notifications
  // ============================================================================

  static String get getNotificationsEndpoint => '$baseUrl/notifications';
  static String getNotificationDetailEndpoint(int notifId) =>
      '$baseUrl/notifications/$notifId';
  static String markAsReadEndpoint(int notifId) =>
      '$baseUrl/notifications/$notifId/read';
  static String get markAllAsReadEndpoint =>
      '$baseUrl/notifications/mark-all-read';
  static String deleteNotificationEndpoint(int notifId) =>
      '$baseUrl/notifications/$notifId';

  // ============================================================================
  // API ENDPOINTS - Blocks (Blockchain-like)
  // ============================================================================

  static String get getBlocksEndpoint => '$baseUrl/blocks';
  static String getBlockDetailEndpoint(int blockId) =>
      '$baseUrl/blocks/$blockId';
  static String getBlockByTransactionEndpoint(int txId) =>
      '$baseUrl/blocks/transaction/$txId';
  static String get validateBlockchainEndpoint => '$baseUrl/blocks/validate';

  // ============================================================================
  // API ENDPOINTS - Admin
  // ============================================================================

  static String get adminDashboardEndpoint => '$baseUrl/admin/dashboard';
  static String get adminStatsEndpoint => '$baseUrl/admin/stats';
  static String get adminUsersEndpoint => '$baseUrl/admin/users';
  static String adminUserDetailEndpoint(int userId) =>
      '$baseUrl/admin/users/$userId';
  static String adminBlockUserEndpoint(int userId) =>
      '$baseUrl/admin/users/$userId/block';
  static String adminUnblockUserEndpoint(int userId) =>
      '$baseUrl/admin/users/$userId/unblock';

  // ============================================================================
  // API ENDPOINTS - File Upload
  // ============================================================================

  static String get uploadFileEndpoint => '$baseUrl/upload';
  static String get uploadImageEndpoint => '$baseUrl/upload/image';
  static String get uploadDocumentEndpoint => '$baseUrl/upload/document';
  static String getFileEndpoint(String fileUrl) => fileUrl; // Direct URL

  // ============================================================================
  // WEBSOCKET ENDPOINTS
  // ============================================================================

  static const Map<String, String> _wsUrls = {
    dev: 'ws://localhost:3000',
    staging: 'wss://staging-api.yourapp.com',
    prod: 'wss://api.yourapp.com',
  };

  static String get wsUrl => _wsUrls[current]!;
  static String get wsNotificationsEndpoint => '$wsUrl/notifications';
  static String get wsTradingEndpoint => '$wsUrl/trading';

  // ============================================================================
  // API CONFIGURATION
  // ============================================================================

  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  static const int sendTimeout = 30000; // 30 seconds

  // ============================================================================
  // ENVIRONMENT CHECKS
  // ============================================================================

  static bool get isDevelopment => current == dev;
  static bool get isStaging => current == staging;
  static bool get isProduction => current == prod;

  /// Get environment name
  static String get environmentName {
    switch (current) {
      case dev:
        return 'Development';
      case staging:
        return 'Staging';
      case prod:
        return 'Production';
      default:
        return 'Unknown';
    }
  }

  // ============================================================================
  // EXTERNAL SERVICE URLS
  // ============================================================================

  static const String termsAndConditionsUrl = 'https://yourapp.com/terms';
  static const String privacyPolicyUrl = 'https://yourapp.com/privacy';
  static const String helpCenterUrl = 'https://help.yourapp.com';
  static const String supportEmail = 'support@yourapp.com';
  static const String companyWebsite = 'https://yourapp.com';
}
