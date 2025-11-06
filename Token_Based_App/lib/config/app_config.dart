// ============================================================================
// FILE: config/app_config.dart
// ============================================================================
// Runtime application configuration

import 'package:flutter/foundation.dart';

/// Application Constants
class AppConstants {
  static const String appName = 'Assetcoin';
  static const String appVersion = '1.0.0';
}

/// Application Runtime Configuration
///
/// Manages runtime configuration and feature flags for the application.
class AppConfig {
  // Prevent instantiation
  AppConfig._();

  // ============================================================================
  // FEATURE FLAGS
  // ============================================================================

  /// Enable/disable biometric authentication
  static const bool biometricAuthEnabled = true;

  /// Enable/disable push notifications
  static const bool pushNotificationsEnabled = true;

  /// Enable/disable analytics tracking
  static const bool analyticsEnabled = true;

  /// Enable/disable crash reporting
  static const bool crashReportingEnabled = true;

  /// Enable/disable dark mode
  static const bool darkModeEnabled = true;

  /// Enable/disable trading feature
  static const bool tradingEnabled = true;

  /// Enable/disable asset tokenization
  static const bool tokenizationEnabled = true;

  /// Enable/disable admin panel
  static const bool adminPanelEnabled = true;

  /// Enable/disable KYC verification
  static const bool kycEnabled = true;

  /// Enable/disable wallet feature
  static const bool walletEnabled = true;

  /// Enable/disable social sharing
  static const bool socialSharingEnabled = false;

  /// Enable/disable offline mode
  static const bool offlineModeEnabled = true;

  /// Enable/disable debug mode
  static const bool debugMode = kDebugMode;

  // ============================================================================
  // API CONFIGURATION
  // ============================================================================

  /// Enable API logging
  static const bool apiLoggingEnabled = kDebugMode;

  /// Enable API caching
  static const bool apiCachingEnabled = true;

  /// API cache duration in minutes
  static const int apiCacheDuration = 30;

  /// Maximum retry attempts for failed API calls
  static const int maxRetryAttempts = 3;

  /// Delay between retry attempts (milliseconds)
  static const int retryDelay = 1000;

  // ============================================================================
  // SECURITY CONFIGURATION
  // ============================================================================

  /// Require KYC for trading
  static const bool requireKycForTrading = true;

  /// Require KYC for withdrawals
  static const bool requireKycForWithdrawals = true;

  /// Require KYC for asset uploads
  static const bool requireKycForAssetUpload = true;

  /// Session timeout in minutes
  static const int sessionTimeout = 1440; // 24 hours

  /// Maximum login attempts before lockout
  static const int maxLoginAttempts = 5;

  /// Lockout duration in minutes
  static const int lockoutDuration = 30;

  /// Enable two-factor authentication
  static const bool twoFactorAuthEnabled = false;

  // ============================================================================
  // UI CONFIGURATION
  // ============================================================================

  /// Show onboarding on first launch
  static const bool showOnboarding = true;

  /// Number of onboarding screens
  static const int onboardingScreenCount = 3;

  /// Enable splash screen
  static const bool showSplashScreen = true;

  /// Splash screen duration in seconds
  static const int splashScreenDuration = 2;

  /// Enable pull to refresh
  static const bool pullToRefreshEnabled = true;

  /// Enable infinite scroll
  static const bool infiniteScrollEnabled = true;

  /// Items per page for pagination
  static const int itemsPerPage = 20;

  // ============================================================================
  // NOTIFICATION CONFIGURATION
  // ============================================================================

  /// Enable in-app notifications
  static const bool inAppNotificationsEnabled = true;

  /// Enable email notifications
  static const bool emailNotificationsEnabled = true;

  /// Enable SMS notifications
  static const bool smsNotificationsEnabled = false;

  /// Default notification channel for trading
  static const String defaultTradingNotificationChannel = 'in_app';

  /// Default notification channel for wallet
  static const String defaultWalletNotificationChannel = 'in_app';

  /// Default notification channel for system
  static const String defaultSystemNotificationChannel = 'in_app';

  // ============================================================================
  // FILE UPLOAD CONFIGURATION
  // ============================================================================

  /// Supported image formats
  static const List<String> supportedImageFormats = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  /// Supported document formats
  static const List<String> supportedDocumentFormats = ['pdf', 'doc', 'docx'];

  /// Maximum number of images per asset
  static const int maxImagesPerAsset = 5;

  /// Maximum number of documents per KYC
  static const int maxDocumentsPerKyc = 3;

  /// Image compression quality (0-100)
  static const int imageCompressionQuality = 80;

  /// Compress images before upload
  static const bool compressImages = true;

  // ============================================================================
  // TRADING CONFIGURATION
  // ============================================================================

  /// Minimum trade amount
  static const double minTradeAmount = 100.0;

  /// Maximum trade amount
  static const double maxTradeAmount = 1000000.0;

  /// Enable limit orders
  static const bool limitOrdersEnabled = true;

  /// Enable market orders
  static const bool marketOrdersEnabled = true;

  /// Trading fee percentage
  static const double tradingFeePercentage = 0.5; // 0.5%

  // ============================================================================
  // WALLET CONFIGURATION
  // ============================================================================

  /// Minimum withdrawal amount
  static const double minWithdrawalAmount = 500.0;

  /// Maximum withdrawal amount per transaction
  static const double maxWithdrawalAmount = 100000.0;

  /// Minimum deposit amount
  static const double minDepositAmount = 100.0;

  /// Maximum deposit amount per transaction
  static const double maxDepositAmount = 500000.0;

  /// Withdrawal processing time (in hours)
  static const int withdrawalProcessingTime = 24;

  // ============================================================================
  // LOCALIZATION CONFIGURATION
  // ============================================================================

  /// Default language
  static const String defaultLanguage = 'en';

  /// Supported languages
  static const List<String> supportedLanguages = ['en', 'sw'];

  /// Language names
  static const Map<String, String> languageNames = {
    'en': 'English',
    'sw': 'Swahili',
  };

  // ============================================================================
  // BLOCKCHAIN CONFIGURATION
  // ============================================================================

  /// Enable blockchain validation
  static const bool blockchainValidationEnabled = true;

  /// Block generation interval (milliseconds)
  static const int blockGenerationInterval = 5000; // 5 seconds

  /// Maximum blocks to validate at once
  static const int maxBlocksToValidate = 100;

  /// Enable automatic blockchain sync
  static const bool autoBlockchainSync = true;

  // ============================================================================
  // CACHE CONFIGURATION
  // ============================================================================

  /// Enable disk caching
  static const bool diskCacheEnabled = true;

  /// Cache size limit in MB
  static const int cacheSizeLimitMB = 100;

  /// Cache expiry time in hours
  static const int cacheExpiryHours = 24;

  /// Clear cache on logout
  static const bool clearCacheOnLogout = true;

  // ============================================================================
  // LOGGING CONFIGURATION
  // ============================================================================

  /// Enable error logging
  static const bool errorLoggingEnabled = true;

  /// Enable debug logging
  static const bool debugLoggingEnabled = kDebugMode;

  /// Enable network logging
  static const bool networkLoggingEnabled = kDebugMode;

  /// Log to file
  static const bool logToFile = false;

  /// Maximum log file size in MB
  static const int maxLogFileSizeMB = 10;

  // ============================================================================
  // PERFORMANCE CONFIGURATION
  // ============================================================================

  /// Enable performance monitoring
  static const bool performanceMonitoringEnabled = true;

  /// Image cache size
  static const int imageCacheSize = 100;

  /// Enable lazy loading
  static const bool lazyLoadingEnabled = true;

  /// Debounce duration for search (milliseconds)
  static const int searchDebounceDuration = 500;

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Check if feature is enabled
  static bool isFeatureEnabled(String feature) {
    switch (feature.toLowerCase()) {
      case 'biometric':
        return biometricAuthEnabled;
      case 'push_notifications':
        return pushNotificationsEnabled;
      case 'analytics':
        return analyticsEnabled;
      case 'trading':
        return tradingEnabled;
      case 'tokenization':
        return tokenizationEnabled;
      case 'kyc':
        return kycEnabled;
      case 'wallet':
        return walletEnabled;
      case 'admin':
        return adminPanelEnabled;
      case 'offline':
        return offlineModeEnabled;
      case 'dark_mode':
        return darkModeEnabled;
      default:
        return false;
    }
  }

  /// Check if language is supported
  static bool isLanguageSupported(String languageCode) {
    return supportedLanguages.contains(languageCode);
  }

  /// Get language name from code
  static String getLanguageName(String languageCode) {
    return languageNames[languageCode] ?? languageCode;
  }

  /// Check if image format is supported
  static bool isImageFormatSupported(String extension) {
    return supportedImageFormats.contains(extension.toLowerCase());
  }

  /// Check if document format is supported
  static bool isDocumentFormatSupported(String extension) {
    return supportedDocumentFormats.contains(extension.toLowerCase());
  }

  /// Get configuration summary (for debugging)
  static Map<String, dynamic> getConfigSummary() {
    return {
      'app_name': AppConstants.appName,
      'app_version': AppConstants.appVersion,
      'environment': Environment.environmentName,
      'debug_mode': debugMode,
      'features': {
        'biometric_auth': biometricAuthEnabled,
        'push_notifications': pushNotificationsEnabled,
        'analytics': analyticsEnabled,
        'trading': tradingEnabled,
        'tokenization': tokenizationEnabled,
        'kyc': kycEnabled,
        'wallet': walletEnabled,
        'admin_panel': adminPanelEnabled,
        'offline_mode': offlineModeEnabled,
        'dark_mode': darkModeEnabled,
      },
      'security': {
        'require_kyc_for_trading': requireKycForTrading,
        'require_kyc_for_withdrawals': requireKycForWithdrawals,
        'session_timeout': sessionTimeout,
        'max_login_attempts': maxLoginAttempts,
      },
      'api': {
        'base_url': Environment.baseUrl,
        'logging_enabled': apiLoggingEnabled,
        'caching_enabled': apiCachingEnabled,
        'cache_duration': apiCacheDuration,
      },
    };
  }

  /// Print configuration summary (for debugging)
  static void printConfigSummary() {
    if (debugMode) {
      print('============ APP CONFIGURATION ============');
      final config = getConfigSummary();
      config.forEach((key, value) {
        print('$key: $value');
      });
      print('==========================================');
    }
  }

  /// Validate configuration
  static bool validateConfig() {
    // Add validation logic here
    if (sessionTimeout <= 0) {
      debugPrint('Invalid session timeout value');
      return false;
    }

    if (maxLoginAttempts <= 0) {
      debugPrint('Invalid max login attempts value');
      return false;
    }

    if (apiCacheDuration < 0) {
      debugPrint('Invalid API cache duration value');
      return false;
    }

    if (minTradeAmount <= 0 || maxTradeAmount <= minTradeAmount) {
      debugPrint('Invalid trade amount limits');
      return false;
    }

    if (minWithdrawalAmount <= 0 ||
        maxWithdrawalAmount <= minWithdrawalAmount) {
      debugPrint('Invalid withdrawal amount limits');
      return false;
    }

    return true;
  }

  /// Initialize configuration
  static Future<void> initialize() async {
    // Validate configuration
    if (!validateConfig()) {
      throw Exception('Invalid configuration detected');
    }

    // Print configuration summary in debug mode
    if (debugMode) {
      printConfigSummary();
    }

    // Additional initialization logic here
    debugPrint('AppConfig initialized successfully');
  }

  // ============================================================================
  // RUNTIME CONFIGURATION OVERRIDES
  // ============================================================================
  // These can be changed at runtime if needed

  static Map<String, dynamic> _runtimeConfig = {};

  /// Set runtime configuration value
  static void setRuntimeConfig(String key, dynamic value) {
    _runtimeConfig[key] = value;
  }

  /// Get runtime configuration value
  static dynamic getRuntimeConfig(String key, {dynamic defaultValue}) {
    return _runtimeConfig[key] ?? defaultValue;
  }

  /// Clear runtime configuration
  static void clearRuntimeConfig() {
    _runtimeConfig.clear();
  }

  /// Check if runtime config exists
  static bool hasRuntimeConfig(String key) {
    return _runtimeConfig.containsKey(key);
  }
}
