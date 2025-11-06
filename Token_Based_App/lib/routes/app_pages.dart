// ============================================================================
// FILE: routes/app_pages.dart
// ============================================================================
// This file defines all route configurations and their corresponding pages

import 'package:flutter/material.dart';

// Routes
import 'package:asset_coin/routes/app_routes.dart';

// Core / Entry Screens
import 'package:asset_coin/views/splash/splash_screen.dart';
import 'package:asset_coin/views/welcome/welcome_page.dart';

// Auth Screens
import 'package:asset_coin/views/auth/login_page.dart';
import 'package:asset_coin/views/auth/signup_page.dart';
import 'package:asset_coin/views/auth/otp_verification_page.dart';
import 'package:asset_coin/views/auth/forgot_password_page.dart';
import 'package:asset_coin/views/auth/reset_password_page.dart';

import 'package:asset_coin/views/auth/forgot_password_page.dart';
import 'package:asset_coin/views/auth/reset_password_page.dart';

// Home Pages
import 'package:asset_coin/views/home/home_screen.dart';
import 'package:asset_coin/views/home/dashboard_page.dart';

// Wallet Pages
import 'package:asset_coin/views/wallet/wallet_page.dart';
import 'package:asset_coin/views/wallet/transaction_history_page.dart';
import 'package:asset_coin/views/wallet/transaction_detail_page.dart';
import 'package:asset_coin/views/wallet/deposit_page.dart';
import 'package:asset_coin/views/wallet/withdraw_page.dart';

// Asset Pages
import 'package:asset_coin/views/assets/assets_page.dart';
import 'package:asset_coin/views/assets/asset_detail_page.dart';
import 'package:asset_coin/views/assets/asset_upload_page.dart';
import 'package:asset_coin/views/assets/asset_status_page.dart';

// Trading Pages
import 'package:asset_coin/views/trading/trading_page.dart';
import 'package:asset_coin/views/trading/token_detail_page.dart';
import 'package:asset_coin/views/trading/buy_token_page.dart';
import 'package:asset_coin/views/trading/sell_token_page.dart';
import 'package:asset_coin/views/trading/order_history_page.dart';

// Notification Pages
import 'package:asset_coin/views/notifications/notifications_page.dart';
import 'package:asset_coin/views/notifications/notification_detail_page.dart';

// Profile Pages
import 'package:asset_coin/views/profile/profile_page.dart';
import 'package:asset_coin/views/profile/edit_profile_page.dart';
import 'package:asset_coin/views/profile/kyc_verification_page.dart';

// Settings Pages
import 'package:asset_coin/views/settings/settings_page.dart';
import 'package:asset_coin/views/settings/account_settings_page.dart';
import 'package:asset_coin/views/settings/notification_settings_page.dart';
import 'package:asset_coin/views/settings/security_settings_page.dart';
import 'package:asset_coin/views/settings/change_password_page.dart';
import 'package:asset_coin/views/settings/privacy_settings_page.dart';
import 'package:asset_coin/views/settings/about_page.dart';

// Help Pages
import 'package:asset_coin/views/help/help_page.dart';
import 'package:asset_coin/views/help/faq_page.dart';
import 'package:asset_coin/views/help/tutorial_page.dart';
import 'package:asset_coin/views/help/contact_support_page.dart';

// Middleware
import 'package:asset_coin/middleware/auth_middleware.dart';
import 'package:asset_coin/middleware/kyc_middleware.dart';

/// App Pages Configuration
class AppPages {
  // Prevent instantiation
  AppPages._();

  /// Initial route when app starts
  static const String initial = AppRoutes.splash;

  /// All application routes
  static Map<String, WidgetBuilder> get routes => {
    // ========================================================================
    // AUTH ROUTES - No authentication required
    // ========================================================================
    AppRoutes.splash: (context) => const SplashScreen(),
    AppRoutes.welcome: (context) => const WelcomePage(),
    AppRoutes.login: (context) => const LoginPage(),
    AppRoutes.signup: (context) => const SignupPage(),
    AppRoutes.otpVerification: (context) => const OTPVerificationPage(),
    AppRoutes.forgotPassword: (context) => const ForgotPasswordPage(),
    AppRoutes.resetPassword: (context) => const ResetPasswordPage(),

    // ========================================================================
    // MAIN NAVIGATION ROUTES - Require authentication
    // ========================================================================
    AppRoutes.home: (context) =>
        const HomeScreen(), // FIX: Removed AuthGuard wrapper
    AppRoutes.dashboard: (context) =>
        const DashboardPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.profile: (context) =>
        const ProfilePage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.notifications: (context) =>
        const NotificationsPage(), // FIX: Removed AuthGuard wrapper
    // ========================================================================
    // WALLET ROUTES - Require authentication
    // ========================================================================
    AppRoutes.wallet: (context) =>
        const WalletPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.transactionHistory: (context) =>
        const TransactionHistoryPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.transactionDetail: (context) =>
        const TransactionDetailPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.deposit: (context) =>
        const DepositPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.withdraw: (context) =>
        const WithdrawPage(), // FIX: Removed AuthKYCGuard wrapper
    // ========================================================================
    // ASSET ROUTES - Require authentication, some require KYC
    // ========================================================================
    AppRoutes.assets: (context) =>
        const AssetsPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.assetDetail: (context) =>
        const AssetDetailPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.assetUpload: (context) =>
        const AssetUploadPage(), // FIX: Removed AuthKYCGuard wrapper
    AppRoutes.assetEdit: (context) =>
        const AssetEditPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.assetStatus: (context) =>
        const AssetStatusPage(), // FIX: Removed AuthGuard wrapper
    // ========================================================================
    // TRADING ROUTES - Require authentication and KYC
    // ========================================================================
    AppRoutes.trading: (context) =>
        const TradingPage(), // FIX: Removed AuthKYCGuard wrapper
    AppRoutes.tokenDetail: (context) =>
        const TokenDetailPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.buyToken: (context) =>
        const BuyTokenPage(), // FIX: Removed AuthKYCGuard wrapper
    AppRoutes.sellToken: (context) =>
        const SellTokenPage(), // FIX: Removed AuthKYCGuard wrapper
    AppRoutes.orderHistory: (context) =>
        const OrderHistoryPage(), // FIX: Removed AuthGuard wrapper
    // ========================================================================
    // KYC ROUTES - Require authentication
    // ========================================================================
    AppRoutes.kycVerification: (context) =>
        const KYCVerificationPage(), // FIX: Removed AuthGuard wrapper
    // ========================================================================
    // PROFILE & SETTINGS ROUTES - Require authentication
    // ========================================================================
    AppRoutes.editProfile: (context) =>
        const EditProfilePage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.settings: (context) =>
        const SettingsPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.accountSettings: (context) =>
        const AccountSettingsPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.notificationSettings: (context) =>
        const NotificationSettingsPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.securitySettings: (context) =>
        const SecuritySettingsPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.changePassword: (context) =>
        const ChangePasswordPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.privacySettings: (context) =>
        const PrivacySettingsPage(), // FIX: Removed AuthGuard wrapper
    AppRoutes.about: (context) =>
        const AboutPage(), // FIX: Removed AuthGuard wrapper
    // ========================================================================
    // HELP & SUPPORT ROUTES - Public
    // ========================================================================
    AppRoutes.help: (context) => const HelpPage(),
    AppRoutes.faq: (context) => const FAQPage(),
    AppRoutes.tutorial: (context) => const TutorialPage(),
    AppRoutes.contactSupport: (context) => const ContactSupportPage(),

    // ========================================================================
    // UTILITY ROUTES
    // ========================================================================
    AppRoutes.notificationDetail: (context) =>
        const NotificationDetailPage(), // FIX: Removed AuthGuard wrapper
  };

  /// Handle route generation with arguments
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final String? routeName = settings.name;
    final dynamic arguments = settings.arguments;

    // First check if it's a basic route without arguments
    if (routes.containsKey(routeName)) {
      return MaterialPageRoute(
        builder: (context) {
          final widget = routes[routeName]!(context);
          return _wrapWithMiddleware(widget, routeName!);
        },
        settings: settings,
      );
    }

    // Handle routes with arguments
    switch (routeName) {
      case AppRoutes.assetDetail:
        if (arguments is int) {
          return MaterialPageRoute(
            builder: (context) => _wrapWithMiddleware(
              AssetDetailPage(assetId: arguments),
              routeName!,
            ),
          );
        }
        break;

      case AppRoutes.tokenDetail:
        if (arguments is int) {
          return MaterialPageRoute(
            builder: (context) => _wrapWithMiddleware(
              TokenDetailPage(tokenId: arguments),
              routeName!,
            ),
          );
        }
        break;

      case AppRoutes.transactionDetail:
        if (arguments is int) {
          return MaterialPageRoute(
            builder: (context) => _wrapWithMiddleware(
              TransactionDetailPage(transactionId: arguments),
              routeName!,
            ),
          );
        }
        break;

      case AppRoutes.notificationDetail:
        if (arguments is int) {
          return MaterialPageRoute(
            builder: (context) => _wrapWithMiddleware(
              NotificationDetailPage(notificationId: arguments),
              routeName!,
            ),
          );
        }
        break;

      case AppRoutes.assetEdit:
        if (arguments is int) {
          return MaterialPageRoute(
            builder: (context) => _wrapWithMiddleware(
              AssetEditPage(assetId: arguments),
              routeName!,
            ),
          );
        }
        break;

      case AppRoutes.resetPassword:
        if (arguments is Map<String, String>) {
          return MaterialPageRoute(
            builder: (context) => ResetPasswordPage(
              email: arguments['email']!,
              otp: arguments['otp']!,
            ),
          );
        }
        break;
    }

    return null;
  }

  /// Wrap widget with appropriate middleware based on route
  static Widget _wrapWithMiddleware(Widget child, String routeName) {
    // Public routes (no authentication required)
    final publicRoutes = [
      AppRoutes.splash,
      AppRoutes.welcome,
      AppRoutes.login,
      AppRoutes.signup,
      AppRoutes.otpVerification,
      AppRoutes.forgotPassword,
      AppRoutes.resetPassword,
      AppRoutes.help,
      AppRoutes.faq,
      AppRoutes.tutorial,
      AppRoutes.contactSupport,
      AppRoutes.about,
    ];

    if (publicRoutes.contains(routeName)) {
      return child;
    }

    // Routes that require KYC verification
    final kycRequiredRoutes = [
      AppRoutes.assetUpload,
      AppRoutes.buyToken,
      AppRoutes.sellToken,
      AppRoutes.withdraw,
      AppRoutes.trading,
    ];

    if (kycRequiredRoutes.contains(routeName)) {
      return AuthKYCGuard(child: child);
    }

    // All other routes require authentication
    return AuthGuard(child: child);
  }

  /// Handle unknown routes (404)
  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                '404 - Page Not Found',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Route: ${settings.name}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
                },
                child: const Text('Go to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
