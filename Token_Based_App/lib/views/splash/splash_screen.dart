// ============================================================================
// FILE: views/splash/splash_screen.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:asset_coin/config/routes.dart';

// Services
import 'package:asset_coin/services/auth_service.dart';
import 'package:asset_coin/services/db_service.dart';

// Controllers
import 'package:asset_coin/controllers/auth_controller.dart';

// Utils
import 'package:asset_coin/utils/secure_storage.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';
import 'package:asset_coin/themes/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Pre-load essential services
      await Future.wait([
        AuthService.loadCachedToken(),
        DbService.database, // Initialize database
        _authController.checkLoginStatus(),
      ]);

      // Add a small delay for better UX
      await Future.delayed(const Duration(milliseconds: 1500));

      // Navigate based on authentication status
      _navigateToNextScreen();
    } catch (e) {
      debugPrint('Splash screen initialization error: $e');
      // Fallback navigation in case of error
      Get.offAllNamed(AppRoutes.welcome);
    }
  }

  void _navigateToNextScreen() {
    if (_authController.isLoggedIn.value) {
      // User is logged in, go to home screen
      Get.offAllNamed(AppRoutes.home);
    } else {
      // User is not logged in, go to welcome screen
      Get.offAllNamed(AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  size: 60,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 32),

              // App Name
              Text(
                'AssetTokenize',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 32,
                ),
              ),

              const SizedBox(height: 8),

              // Tagline
              Text(
                'Unlock the value of your assets securely',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 60),

              // Loading Indicator
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.white.withOpacity(0.8),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Loading Text
              Text(
                'Loading...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),

      // Bottom safe area padding
      bottomNavigationBar: Container(
        height: MediaQuery.of(context).padding.bottom,
        color: AppColors.primary,
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
