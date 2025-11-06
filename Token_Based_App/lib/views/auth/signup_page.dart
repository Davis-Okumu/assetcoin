// ============================================================================
// FILE: views/auth/signup_page.dart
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
import 'package:Asset_Coin/services/validation_service.dart';
// Widgets
import 'package:Asset_Coin/widgets/forms/text_input.dart';
import 'package:Asset_Coin/widgets/forms/password_input.dart';
import 'package:Asset_Coin/widgets/forms/phone_input.dart';
import 'package:Asset_Coin/widgets/forms/email_input.dart';
import 'package:Asset_Coin/widgets/buttons/custom_button.dart';
import 'package:Asset_Coin/widgets/buttons/loading_button.dart';
import 'package:Asset_Coin/widgets/dialogs/error_dialog.dart';
import 'package:Asset_Coin/widgets/dialogs/success_dialog.dart';
// Utils
import 'package:Asset_Coin/utils/validators.dart';
import 'package:Asset_Coin/utils/formatters.dart';
// Themes
import 'package:Asset_Coin/themes/colors.dart';
import 'package:Asset_Coin/themes/text_styles.dart';
import 'package:Asset_Coin/themes/dimensions.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final AuthController _authController = Get.find<AuthController>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _acceptTerms = false;

  @override
  void initState() {
    super.initState();
    _clearFormFields();
  }

  void _clearFormFields() {
    _authController.firstNameController.clear();
    _authController.lastNameController.clear();
    _authController.nationalIdController.clear();
    _authController.phoneController.clear();
    _authController.emailController.clear();
    _authController.passwordController.clear();
    _authController.confirmPasswordController.clear();
  }

  Future<void> _handleSignup() async {
    if (_formKey.currentState!.validate()) {
      if (!_acceptTerms) {
        ErrorDialog.show(
          context: context,
          title: 'Terms Required',
          message: 'Please accept the terms and conditions to continue.',
        );
        return;
      }

      final success = await _authController.register();
      if (success && mounted) {
        // Navigate to OTP verification page
        Get.toNamed(
          AppRoutes.otpVerification,
          arguments: {
            'identifier': _authController.phoneController.text.trim(),
            'purpose': 'signup',
          },
        );
      }
    }
  }

  void _navigateToLogin() {
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Back Button
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back_ios),
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),

                const SizedBox(height: 20),

                // Logo Section
                _buildLogoSection(),

                const SizedBox(height: 32),

                // Welcome Message
                _buildWelcomeSection(),

                const SizedBox(height: 32),

                // Personal Details Section
                _buildPersonalDetailsSection(),

                const SizedBox(height: 24),

                // Contact Information Section
                _buildContactSection(),

                const SizedBox(height: 24),

                // Security Section
                _buildSecuritySection(),

                const SizedBox(height: 24),

                // Terms & Conditions
                _buildTermsSection(),

                const SizedBox(height: 32),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 32),

                // Login Section
                _buildLoginSection(),

                const SizedBox(height: 20),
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
          'Create your account to get started',
          style: AppTextStyles.headline1.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Join thousands managing their assets digitally',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildPersonalDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personal Details',
          style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),

        // First Name
        TextInput(
          label: 'First Name',
          controller: _authController.firstNameController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your first name';
            }
            if (!ValidationService.isAlphabetic(value)) {
              return 'Name should contain only letters';
            }
            if (value.length < AppConstants.minNameLength) {
              return 'Name must be at least ${AppConstants.minNameLength} characters';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Last Name
        TextInput(
          label: 'Last Name',
          controller: _authController.lastNameController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your last name';
            }
            if (!ValidationService.isAlphabetic(value)) {
              return 'Name should contain only letters';
            }
            if (value.length < AppConstants.minNameLength) {
              return 'Name must be at least ${AppConstants.minNameLength} characters';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // National ID
        TextInput(
          label: 'National ID Number',
          controller: _authController.nationalIdController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your national ID';
            }
            if (!ValidationService.isValidNationalId(value)) {
              return 'Please enter a valid national ID';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact Information',
          style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),

        // Phone Number
        PhoneInput(
          label: 'Phone Number',
          controller: _authController.phoneController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your phone number';
            }
            if (!ValidationService.isValidPhone(value)) {
              return 'Please enter a valid phone number';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Email Address
        EmailInput(
          label: 'Email Address',
          controller: _authController.emailController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email address';
            }
            if (!ValidationService.isValidEmail(value)) {
              return 'Please enter a valid email address';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Security',
          style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),

        // Password
        PasswordInput(
          label: 'Password',
          controller: _authController.passwordController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a password';
            }
            final validation = ValidationService.validatePassword(value);
            if (!validation['isValid'] as bool) {
              return 'Password must be at least ${AppConstants.minPasswordLength} characters with uppercase, lowercase, number, and special character';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Confirm Password
        PasswordInput(
          label: 'Confirm Password',
          controller: _authController.confirmPasswordController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password';
            }
            if (value != _authController.passwordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTermsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Checkbox(
              value: _acceptTerms,
              onChanged: (value) {
                setState(() {
                  _acceptTerms = value ?? false;
                });
              },
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _acceptTerms = !_acceptTerms;
                  });
                },
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Terms and Conditions',
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'National ID is required for KYC verification as per regulatory requirements',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Sign Up Button
        Obx(
          () => LoadingButton(
            label: 'Create Account',
            isLoading: _authController.isLoading.value,
            onPressed: _handleSignup,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginSection() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Already have an account? ',
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
          ),
          GestureDetector(
            onTap: _navigateToLogin,
            child: Text(
              'Sign in',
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
