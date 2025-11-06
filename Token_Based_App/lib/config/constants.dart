// ============================================================================
// FILE: config/constants.dart
// ============================================================================
// Application-wide constants, strings, and static values

import 'package:flutter/material.dart';

/// Application Constants
///
/// Contains all app-wide constants including strings, keys, limits,
/// and configuration values used throughout the application.
class AppConstants {
  // Prevent instantiation
  AppConstants._();

  // ============================================================================
  // APP INFORMATION
  // ============================================================================

  static const String appName = 'AssetCoin';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Unlock the value of your assets securely';
  static const String appDescription =
      'Tokenize your assets and trade them securely on our marketplace';
  static const String companyName = 'TokenAsset Inc.';

  // ============================================================================
  // SHARED PREFERENCES KEYS
  // ============================================================================

  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyUserEmail = 'user_email';
  static const String keyUserPhone = 'user_phone';
  static const String keyKycStatus = 'kyc_status';
  static const String keyLoginTimestamp = 'login_timestamp';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLanguage = 'language';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyFirstLaunch = 'first_launch';
  static const String keyOnboardingComplete = 'onboarding_complete';

  // ============================================================================
  // LOCAL DATABASE KEYS
  // ============================================================================

  static const String dbName = 'token_asset.db';
  static const int dbVersion = 1;

  // Table names
  static const String tableUsers = 'users';
  static const String tableAssets = 'assets';
  static const String tableTokens = 'tokens';
  static const String tableTransactions = 'transactions';
  static const String tableBlocks = 'blocks';
  static const String tableNotifications = 'notifications';
  static const String tableWallets = 'wallets';
  static const String tableKycLogs = 'kyc_logs';

  // ============================================================================
  // VALIDATION LIMITS
  // ============================================================================

  // Password
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;

  // Name
  static const int minNameLength = 2;
  static const int maxNameLength = 100;

  // Phone
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 20;

  // National ID
  static const int minNationalIdLength = 5;
  static const int maxNationalIdLength = 50;

  // Asset Title
  static const int minAssetTitleLength = 5;
  static const int maxAssetTitleLength = 255;

  // Asset Description
  static const int minAssetDescriptionLength = 20;
  static const int maxAssetDescriptionLength = 5000;

  // OTP
  static const int otpLength = 6;
  static const int otpExpiryMinutes = 10;

  // File Sizes (in bytes)
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxDocumentSize = 10 * 1024 * 1024; // 10MB

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // ============================================================================
  // ASSET TYPES
  // ============================================================================

  static const List<String> assetTypes = [
    'land',
    'livestock',
    'produce',
    'vehicle',
    'other',
  ];

  static const Map<String, String> assetTypeLabels = {
    'land': 'Land',
    'livestock': 'Livestock',
    'produce': 'Produce',
    'vehicle': 'Vehicle',
    'other': 'Other',
  };

  static const Map<String, IconData> assetTypeIcons = {
    'land': Icons.landscape,
    'livestock': Icons.pets,
    'produce': Icons.grass,
    'vehicle': Icons.directions_car,
    'other': Icons.category,
  };

  // ============================================================================
  // STATUS VALUES
  // ============================================================================

  // Asset Status
  static const String assetStatusPending = 'pending';
  static const String assetStatusApproved = 'approved';
  static const String assetStatusTokenized = 'tokenized';
  static const String assetStatusRejected = 'rejected';

  // KYC Status
  static const String kycStatusPending = 'pending';
  static const String kycStatusVerified = 'verified';
  static const String kycStatusRejected = 'rejected';

  // Notification Status
  static const String notificationStatusNew = 'new';
  static const String notificationStatusViewed = 'viewed';

  // User Roles
  static const String roleUser = 'user';
  static const String roleAdmin = 'admin';

  // ============================================================================
  // NOTIFICATION TYPES
  // ============================================================================

  static const String notificationTypeSystem = 'system';
  static const String notificationTypeTrading = 'trading';
  static const String notificationTypeWallet = 'wallet';

  static const Map<String, String> notificationTypeLabels = {
    notificationTypeSystem: 'System',
    notificationTypeTrading: 'Trading',
    notificationTypeWallet: 'Wallet',
  };

  static const Map<String, IconData> notificationTypeIcons = {
    notificationTypeSystem: Icons.info,
    notificationTypeTrading: Icons.show_chart,
    notificationTypeWallet: Icons.account_balance_wallet,
  };

  static const Map<String, Color> notificationTypeColors = {
    notificationTypeSystem: Colors.blue,
    notificationTypeTrading: Colors.green,
    notificationTypeWallet: Colors.orange,
  };

  // ============================================================================
  // UI CONSTANTS
  // ============================================================================

  // Padding & Margins
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  // Border Radius
  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 24.0;

  // Icon Sizes
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeXLarge = 48.0;

  // Font Sizes
  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 14.0;
  static const double fontSizeLarge = 16.0;
  static const double fontSizeXLarge = 20.0;
  static const double fontSizeXXLarge = 24.0;

  // Button Heights
  static const double buttonHeightSmall = 36.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;

  // Animation Durations
  static const Duration animationDurationShort = Duration(milliseconds: 200);
  static const Duration animationDurationMedium = Duration(milliseconds: 300);
  static const Duration animationDurationLong = Duration(milliseconds: 500);

  // Snackbar Duration
  static const Duration snackbarDuration = Duration(seconds: 3);
  static const Duration snackbarDurationLong = Duration(seconds: 5);

  // ============================================================================
  // CURRENCY
  // ============================================================================

  static const String currencySymbol = 'KES';
  static const String currencyName = 'Kenyan Shilling';
  static const String currencyCode = 'KES';
  static const int currencyDecimals = 2;

  // ============================================================================
  // DATE & TIME FORMATS
  // ============================================================================

  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy, HH:mm';
  static const String timeFormat = 'HH:mm';
  static const String fullDateFormat = 'EEEE, dd MMMM yyyy';
  static const String shortDateFormat = 'dd/MM/yyyy';

  // ============================================================================
  // REGEX PATTERNS
  // ============================================================================

  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phonePattern = r'^\+?[0-9]{10,20}$';
  static const String passwordPattern =
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$';
  static const String nationalIdPattern = r'^[A-Z0-9]{5,50}$';
  static const String numbersOnlyPattern = r'^[0-9]+$';
  static const String alphaNumericPattern = r'^[a-zA-Z0-9]+$';

  // ============================================================================
  // ERROR MESSAGES
  // ============================================================================

  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork =
      'No internet connection. Please check your network.';
  static const String errorTimeout = 'Request timeout. Please try again.';
  static const String errorServerUnavailable =
      'Server is currently unavailable.';
  static const String errorUnauthorized = 'Unauthorized. Please login again.';
  static const String errorForbidden =
      'You do not have permission to perform this action.';
  static const String errorNotFound = 'Resource not found.';
  static const String errorInvalidCredentials = 'Invalid email or password.';
  static const String errorEmailExists = 'Email already exists.';
  static const String errorPhoneExists = 'Phone number already exists.';

  // ============================================================================
  // SUCCESS MESSAGES
  // ============================================================================

  static const String successLogin = 'Login successful!';
  static const String successSignup = 'Account created successfully!';
  static const String successPasswordChanged = 'Password changed successfully!';
  static const String successProfileUpdated = 'Profile updated successfully!';
  static const String successAssetUploaded = 'Asset uploaded successfully!';
  static const String successKycSubmitted = 'KYC submitted successfully!';
  static const String successTransactionComplete =
      'Transaction completed successfully!';

  // ============================================================================
  // VALIDATION MESSAGES
  // ============================================================================

  static const String validationEmailRequired = 'Email is required';
  static const String validationEmailInvalid = 'Please enter a valid email';
  static const String validationPasswordRequired = 'Password is required';
  static const String validationPasswordTooShort =
      'Password must be at least 8 characters';
  static const String validationPasswordWeak =
      'Password must contain uppercase, lowercase, number, and special character';
  static const String validationPasswordMismatch = 'Passwords do not match';
  static const String validationPhoneRequired = 'Phone number is required';
  static const String validationPhoneInvalid =
      'Please enter a valid phone number';
  static const String validationNameRequired = 'Name is required';
  static const String validationNationalIdRequired = 'National ID is required';
  static const String validationNationalIdInvalid =
      'Please enter a valid National ID';

  // ============================================================================
  // IMAGE ASSETS
  // ============================================================================

  static const String logoPath = 'assets/images/logo.png';
  static const String logoWhitePath = 'assets/images/logo_white.png';
  static const String placeholderImagePath = 'assets/images/placeholder.png';
  static const String noDataImagePath = 'assets/images/no_data.png';
  static const String welcomeImagePath = 'assets/images/welcome.png';

  // ============================================================================
  // SUPPORT & CONTACT
  // ============================================================================

  static const String supportEmail = 'support@tokenasset.com';
  static const String supportPhone = '+254712345678';
  static const String supportWhatsApp = '+254712345678';
  static const String facebookUrl = 'https://facebook.com/tokenasset';
  static const String twitterUrl = 'https://twitter.com/tokenasset';
  static const String instagramUrl = 'https://instagram.com/tokenasset';
  static const String linkedinUrl = 'https://linkedin.com/company/tokenasset';

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Get asset type label from value
  static String getAssetTypeLabel(String type) {
    return assetTypeLabels[type] ?? type;
  }

  /// Get asset type icon from value
  static IconData getAssetTypeIcon(String type) {
    return assetTypeIcons[type] ?? Icons.category;
  }

  /// Get notification type label from value
  static String getNotificationTypeLabel(String type) {
    return notificationTypeLabels[type] ?? type;
  }

  /// Get notification type icon from value
  static IconData getNotificationTypeIcon(String type) {
    return notificationTypeIcons[type] ?? Icons.info;
  }

  /// Get notification type color from value
  static Color getNotificationTypeColor(String type) {
    return notificationTypeColors[type] ?? Colors.grey;
  }
}
