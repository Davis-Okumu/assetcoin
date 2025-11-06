// ============================================================================
// FILE: views/auth/forgot_password_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:Asset_Coin/config/routes.dart';

// Models
import 'package:Asset_Coin/models/api_response.dart';

// Services
import 'package:Asset_Coin/services/auth_service.dart';

// Widgets
import 'package:Asset_Coin/widgets/forms/email_input.dart';
import 'package:Asset_Coin/widgets/buttons/custom_button.dart';
import 'package:Asset_Coin/widgets/dialogs/error_dialog.dart';
import 'package:Asset_Coin/widgets/dialogs/success_dialog.dart';

// Utils
import 'package:Asset_Coin/utils/validators.dart';

// Themes
import 'package:Asset_Coin/themes/colors.dart';
import 'package:Asset_Coin/themes/text_styles.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _handlePasswordReset() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        await AuthService.requestPasswordReset(_emailController.text.trim());

        if (mounted) {
          SuccessDialog.show(
            context: context,
            title: 'Reset Email Sent',
            message:
                'Check your email for password reset instructions. '
                'If you don\'t see it, check your spam folder.',
          ).then((_) {
            Get.offAllNamed(AppRoutes.login);
          });
        }
      } catch (e) {
        if (mounted) {
          ErrorDialog.show(
            context: context,
            title: 'Reset Failed',
            message: 'Failed to send reset email. Please try again.',
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _navigateToLogin() {
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Back Button
                IconButton(
                  onPressed: _navigateToLogin,
                  icon: const Icon(Icons.arrow_back_ios),
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),

                const SizedBox(height: 40),

                // Logo Section
                _buildLogoSection(),

                const SizedBox(height: 32),

                // Header Section
                _buildHeaderSection(),

                const SizedBox(height: 32),

                // Input Section
                _buildInputSection(),

                const SizedBox(height: 32),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 32),

                // Footer Section
                _buildFooterSection(),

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
            child: const Icon(Icons.lock_reset, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            'AssetCoin',
            style: AppTextStyles.headline2.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reset Your Password',
          style: AppTextStyles.headline1.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter your email address and we\'ll send you instructions to reset your password.',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email Address',
          style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        EmailInput(
          label: 'Enter your email',
          controller: _emailController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email address';
            }
            final validationResult = Validators.validateEmail(value);
            if (validationResult != null) {
              return validationResult;
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handlePasswordReset,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.0,
                    ),
                  )
                : Text(
                    'Send Reset Instructions',
                    style: AppTextStyles.buttonText.copyWith(
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooterSection() {
    return Center(
      child: GestureDetector(
        onTap: _navigateToLogin,
        child: RichText(
          text: TextSpan(
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
            children: [
              const TextSpan(text: 'Remember your password? '),
              TextSpan(
                text: 'Back to Login',
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
