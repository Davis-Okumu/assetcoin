// ============================================================================
// FILE: views/auth/login_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:Asset_Coin/config/routes.dart';
import 'package:Asset_Coin/config/constants.dart';

// Models
import 'package:Asset_Coin/models/user.dart';
import 'package:Asset_Coin/models/api_response.dart';

// Controllers
import 'package:Asset_Coin/controllers/auth_controller.dart';

// Services
import 'package:Asset_Coin/services/auth_service.dart';
import 'package:Asset_Coin/services/biometric_service.dart';

// Widgets
import 'package:Asset_Coin/widgets/forms/text_input.dart';
import 'package:Asset_Coin/widgets/forms/password_input.dart';
import 'package:Asset_Coin/widgets/buttons/custom_button.dart';
import 'package:Asset_Coin/widgets/buttons/loading_button.dart';
import 'package:Asset_Coin/widgets/dialogs/error_dialog.dart';
import 'package:Asset_Coin/widgets/dialogs/loading_dialog.dart';

// Utils
import 'package:Asset_Coin/utils/validators.dart';
import 'package:Asset_Coin/utils/secure_storage.dart';

// Themes
import 'package:Asset_Coin/themes/colors.dart';
import 'package:Asset_Coin/themes/text_styles.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthController _authController = Get.find<AuthController>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    await _authController.checkBiometricStatus();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final success = await _authController.login();
      if (success && mounted) {
        Get.offAllNamed(AppRoutes.home);
      }
    }
  }

  Future<void> _handleBiometricLogin() async {
    final success = await _authController.loginWithBiometric();
    if (success && mounted) {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  void _navigateToSignup() {
    Get.toNamed(AppRoutes.signup);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // Logo Section
                _buildLogoSection(),

                const SizedBox(height: 40),

                // Welcome Message
                _buildWelcomeSection(),

                const SizedBox(height: 32),

                // Form Section
                _buildFormSection(),

                const SizedBox(height: 24),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 32),

                // Sign Up Section
                _buildSignupSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.account_balance_wallet,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.appName,
            style: AppTextStyles.headline2.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Invest with us',
          style: AppTextStyles.headline1.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Welcome back! Please sign in to your account',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildFormSection() {
    return Column(
      children: [
        // Email/Phone Input
        TextInput(
          label: 'Email or Phone Number',
          controller: _authController.emailController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email or phone number';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Password Input
        PasswordInput(
          label: 'Password',
          controller: _authController.passwordController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your password';
            }
            if (value.length < AppConstants.minPasswordLength) {
              return 'Password must be at least ${AppConstants.minPasswordLength} characters';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Remember Me & Forgot Password
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Remember Me
            Row(
              children: [
                Obx(
                  () => Checkbox(
                    value: _authController.rememberMe.value,
                    onChanged: (value) {
                      _authController.rememberMe.value = value ?? false;
                    },
                  ),
                ),
                Text(
                  'Remember me',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),

            // Forgot Password
            TextButton(
              onPressed: () {
                // Navigate to forgot password page
                // Get.toNamed(Routes.forgotPassword);
              },
              child: Text(
                'Forgot Password?',
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Login Button
        Obx(
          () => LoadingButton(
            label: 'Sign In',
            isLoading: _authController.isLoading.value,
            onPressed: _handleLogin,
          ),
        ),

        const SizedBox(height: 16),

        // Biometric Login (if available)
        Obx(() {
          if (_authController.biometricEnabled.value) {
            return OutlinedButton.icon(
              onPressed: _handleBiometricLogin,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.fingerprint),
              label: Text(
                'Use Biometric',
                style: AppTextStyles.buttonText.copyWith(
                  color: AppColors.primary,
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildSignupSection() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'New here? ',
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
          ),
          GestureDetector(
            onTap: _navigateToSignup,
            child: Text(
              'Sign up',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
