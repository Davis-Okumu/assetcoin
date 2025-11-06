// ============================================================================
// app_routes.dart - Named Route Constants
// ============================================================================
// This file contains all named route constants used throughout the app
// Usage: Navigator.pushNamed(context, AppRoutes.home);
// ============================================================================

/// Application Route Constants
///
/// Contains all named routes used in the application organized by feature.
/// Use these constants instead of hardcoded strings for type-safety and
/// easier refactoring.
class AppRoutes {
  // Prevent instantiation
  AppRoutes._();

  // ============================================================================
  // AUTH ROUTES - Authentication & Onboarding
  // ============================================================================

  /// Splash screen route - Initial loading screen
  static const String splash = '/splash';

  /// Welcome/Onboarding screen route
  static const String welcome = '/welcome';

  /// Login screen route
  static const String login = '/login';

  /// Sign up/Registration screen route
  static const String signup = '/signup';

  /// OTP verification screen route
  static const String otpVerification = '/otp-verification';

  /// Forgot password screen route
  static const String forgotPassword = '/forgot-password';

  /// Reset password screen route
  static const String resetPassword = '/reset-password';

  // ============================================================================
  // MAIN NAVIGATION ROUTES - Core App Screens
  // ============================================================================

  /// Home/Dashboard screen route (main landing after login)
  static const String home = '/home';

  /// Dashboard with statistics and overview
  static const String dashboard = '/dashboard';

  /// User profile screen route
  static const String profile = '/profile';

  /// Notifications list screen route
  static const String notifications = '/notifications';

  /// Single notification detail screen route
  static const String notificationDetail = '/notification-detail';

  // ============================================================================
  // WALLET ROUTES - Financial Operations
  // ============================================================================

  /// Main wallet screen showing balances
  static const String wallet = '/wallet';

  /// Transaction history list screen
  static const String transactionHistory = '/transaction-history';

  /// Single transaction detail screen
  static const String transactionDetail = '/transaction-detail';

  /// Deposit funds screen
  static const String deposit = '/deposit';

  /// Withdraw funds screen (requires KYC)
  static const String withdraw = '/withdraw';

  // ============================================================================
  // ASSET ROUTES - Asset Management
  // ============================================================================

  /// Assets list screen showing user's assets
  static const String assets = '/assets';

  /// Single asset detail screen
  static const String assetDetail = '/asset-detail';

  /// Upload new asset screen (requires KYC)
  static const String assetUpload = '/asset-upload';

  /// Edit existing asset screen
  static const String assetEdit = '/asset-edit';

  /// Asset approval status tracking screen
  static const String assetStatus = '/asset-status';

  // ============================================================================
  // TRADING ROUTES - Token Marketplace
  // ============================================================================

  /// Trading marketplace screen (requires KYC)
  static const String trading = '/trading';

  /// Token detail information screen
  static const String tokenDetail = '/token-detail';

  /// Buy tokens screen (requires KYC)
  static const String buyToken = '/buy-token';

  /// Sell tokens screen (requires KYC)
  static const String sellToken = '/sell-token';

  /// Trading order history screen
  static const String orderHistory = '/order-history';

  // ============================================================================
  // KYC ROUTES - Know Your Customer Verification
  // ============================================================================

  /// KYC verification upload screen
  static const String kycVerification = '/kyc-verification';

  /// KYC pending status screen
  static const String kycPending = '/kyc-pending';

  /// KYC rejected screen with resubmission
  static const String kycRejected = '/kyc-rejected';

  /// KYC document upload screen
  static const String kycUpload = '/kyc-upload';

  /// KYC status tracking screen
  static const String kycStatus = '/kyc-status';

  // ============================================================================
  // PROFILE & SETTINGS ROUTES - User Management
  // ============================================================================

  /// Edit user profile screen
  static const String editProfile = '/edit-profile';

  /// Main settings menu screen
  static const String settings = '/settings';

  /// Account settings screen
  static const String accountSettings = '/account-settings';

  /// Notification preferences screen
  static const String notificationSettings = '/notification-settings';

  /// Security settings screen (2FA, biometric, etc.)
  static const String securitySettings = '/security-settings';

  /// Change password screen
  static const String changePassword = '/change-password';

  /// Privacy settings screen
  static const String privacySettings = '/privacy-settings';

  /// About app screen
  static const String about = '/about';

  /// Terms and conditions screen
  static const String termsAndConditions = '/terms-and-conditions';

  /// Privacy policy screen
  static const String privacyPolicy = '/privacy-policy';

  // ============================================================================
  // HELP & SUPPORT ROUTES - User Assistance
  // ============================================================================

  /// Help center main screen
  static const String help = '/help';

  /// Frequently Asked Questions screen
  static const String faq = '/faq';

  /// App tutorial/walkthrough screen
  static const String tutorial = '/tutorial';

  /// Contact support screen
  static const String contactSupport = '/contact-support';

  /// Educational content about tokenization
  static const String education = '/education';

  /// What is tokenization explainer
  static const String whatIsTokenization = '/what-is-tokenization';

  /// How to use assets for liquidity guide
  static const String howToUseLiquidity = '/how-to-use-liquidity';

  // ============================================================================
  // ADMIN ROUTES - Admin Panel (Role: Admin)
  // ============================================================================

  /// Admin dashboard screen
  static const String adminDashboard = '/admin-dashboard';

  /// Admin asset management screen
  static const String adminAssets = '/admin-assets';

  /// Admin asset approval screen
  static const String adminAssetApproval = '/admin-asset-approval';

  /// Admin user management screen
  static const String adminUsers = '/admin-users';

  /// Admin KYC verification screen
  static const String adminKyc = '/admin-kyc';

  /// Admin KYC approval screen
  static const String adminKycApproval = '/admin-kyc-approval';

  /// Admin analytics screen
  static const String adminAnalytics = '/admin-analytics';

  /// Admin settings screen
  static const String adminSettings = '/admin-settings';

  // ============================================================================
  // UTILITY ROUTES - Supporting Screens
  // ============================================================================

  /// Full screen image viewer
  static const String imageViewer = '/image-viewer';

  /// PDF document viewer
  static const String pdfViewer = '/pdf-viewer';

  /// Web view for external links
  static const String webView = '/web-view';

  /// QR code scanner
  static const String qrScanner = '/qr-scanner';

  /// QR code generator/display
  static const String qrGenerator = '/qr-generator';

  /// Search screen
  static const String search = '/search';

  // ============================================================================
  // HELPER METHODS - Route Classification
  // ============================================================================

  /// Get all public routes (accessible without authentication)
  /// These routes don't require login
  static List<String> get publicRoutes => [
    splash,
    welcome,
    login,
    signup,
    otpVerification,
    forgotPassword,
    resetPassword,
    about,
    termsAndConditions,
    privacyPolicy,
    help,
    faq,
    tutorial,
    contactSupport,
    education,
    whatIsTokenization,
    howToUseLiquidity,
  ];

  /// Get all protected routes (require authentication)
  /// User must be logged in to access these routes
  static List<String> get protectedRoutes => [
    home,
    dashboard,
    profile,
    wallet,
    assets,
    trading,
    settings,
    notifications,
    transactionHistory,
    orderHistory,
    editProfile,
    accountSettings,
    notificationSettings,
    securitySettings,
    changePassword,
    privacySettings,
  ];

  /// Get all routes that require KYC verification
  /// User must have verified KYC status
  static List<String> get kycRequiredRoutes => [
    assetUpload,
    buyToken,
    sellToken,
    withdraw,
    trading,
  ];

  /// Get all admin routes (require admin role)
  /// Only accessible by users with admin role
  static List<String> get adminRoutes => [
    adminDashboard,
    adminAssets,
    adminAssetApproval,
    adminUsers,
    adminKyc,
    adminKycApproval,
    adminAnalytics,
    adminSettings,
  ];

  /// Get all KYC-related routes
  static List<String> get kycRoutes => [
    kycVerification,
    kycPending,
    kycRejected,
    kycUpload,
    kycStatus,
  ];

  /// Get all wallet-related routes
  static List<String> get walletRoutes => [
    wallet,
    transactionHistory,
    transactionDetail,
    deposit,
    withdraw,
  ];

  /// Get all asset-related routes
  static List<String> get assetRoutes => [
    assets,
    assetDetail,
    assetUpload,
    assetEdit,
    assetStatus,
  ];

  /// Get all trading-related routes
  static List<String> get tradingRoutes => [
    trading,
    tokenDetail,
    buyToken,
    sellToken,
    orderHistory,
  ];

  // ============================================================================
  // ROUTE VALIDATION METHODS
  // ============================================================================

  /// Check if a route is public (no authentication required)
  static bool isPublicRoute(String route) {
    return publicRoutes.contains(route);
  }

  /// Check if a route is protected (authentication required)
  static bool isProtectedRoute(String route) {
    return protectedRoutes.contains(route) ||
        kycRequiredRoutes.contains(route) ||
        adminRoutes.contains(route);
  }

  /// Check if a route requires KYC verification
  static bool requiresKYC(String route) {
    return kycRequiredRoutes.contains(route);
  }

  /// Check if a route is admin only
  static bool isAdminRoute(String route) {
    return adminRoutes.contains(route);
  }

  /// Check if a route exists in the app
  static bool routeExists(String route) {
    return publicRoutes.contains(route) ||
        protectedRoutes.contains(route) ||
        kycRequiredRoutes.contains(route) ||
        adminRoutes.contains(route) ||
        kycRoutes.contains(route);
  }

  /// Get the default route based on authentication status
  /// - Not authenticated → login
  /// - Authenticated, no KYC → kycVerification
  /// - Authenticated, KYC verified → home
  static String getDefaultRoute({
    required bool isAuthenticated,
    required bool isKYCVerified,
  }) {
    if (!isAuthenticated) {
      return login;
    }

    if (!isKYCVerified) {
      return kycVerification;
    }

    return home;
  }

  /// Get the initial route when app starts
  static String get initialRoute => splash;

  // ============================================================================
  // ROUTE GROUPS FOR NAVIGATION
  // ============================================================================

  /// Bottom navigation routes (main tabs)
  static List<String> get bottomNavRoutes => [
    home,
    wallet,
    assets,
    trading,
    profile,
  ];

  /// Settings menu routes
  static List<String> get settingsMenuRoutes => [
    accountSettings,
    notificationSettings,
    securitySettings,
    privacySettings,
    changePassword,
    help,
    about,
  ];

  /// Quick action routes (accessible from home)
  static List<String> get quickActionRoutes => [
    deposit,
    withdraw,
    assetUpload,
    buyToken,
    sellToken,
  ];

  // ============================================================================
  // DEBUGGING & UTILITY
  // ============================================================================

  /// Get all routes in the app (for debugging)
  static List<String> get allRoutes => [
    ...publicRoutes,
    ...protectedRoutes,
    ...kycRequiredRoutes,
    ...adminRoutes,
    ...kycRoutes,
  ];

  /// Print all routes (for debugging)
  static void printAllRoutes() {
    print('============ APP ROUTES ============');
    print('Total Routes: ${allRoutes.length}');
    print('\n--- Public Routes (${publicRoutes.length}) ---');
    for (var route in publicRoutes) {
      print('  $route');
    }
    print('\n--- Protected Routes (${protectedRoutes.length}) ---');
    for (var route in protectedRoutes) {
      print('  $route');
    }
    print('\n--- KYC Required Routes (${kycRequiredRoutes.length}) ---');
    for (var route in kycRequiredRoutes) {
      print('  $route');
    }
    print('\n--- Admin Routes (${adminRoutes.length}) ---');
    for (var route in adminRoutes) {
      print('  $route');
    }
    print('====================================');
  }

  /// Get route category
  static String getRouteCategory(String route) {
    if (publicRoutes.contains(route)) return 'Public';
    if (adminRoutes.contains(route)) return 'Admin';
    if (kycRequiredRoutes.contains(route)) return 'KYC Required';
    if (protectedRoutes.contains(route)) return 'Protected';
    if (kycRoutes.contains(route)) return 'KYC';
    return 'Unknown';
  }
}
