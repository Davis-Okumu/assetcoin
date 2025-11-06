// ============================================================================
// FILE: views/auth/reset_password_page.dart
// ============================================================================

import 'package:flutter/material.dart';

// Config
import 'package:Asset_Coin/config/routes.dart';

// Models
import 'package:Asset_Coin/models/api_response.dart';

// Services
import 'package:Asset_Coin/services/auth_service.dart';

// Widgets
import 'package:Asset_Coin/widgets/forms/password_input.dart';
import 'package:Asset_Coin/widgets/buttons/custom_button.dart';
import 'package:Asset_Coin/widgets/dialogs/error_dialog.dart';
import 'package:Asset_Coin/widgets/dialogs/success_dialog.dart';

// Utils
import 'package:Asset_Coin/utils/validators.dart';

// Themes
import 'package:Asset_Coin/themes/colors.dart';
import 'package:Asset_Coin/themes/text_styles.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email;
  final String otp;

  const ResetPasswordPage({super.key, required this.email, required this.otp});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String? _passwordError;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() {
        _passwordError = 'Passwords do not match';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _passwordError = null;
    });

    try {
      // Note: This would need to be updated if AuthService returns ApiResponse
      // Currently AuthService.resetPassword returns Future<void>
      await AuthService.resetPassword(
        email: widget.email,
        otp: widget.otp,
        newPassword: _newPasswordController.text,
      );

      // If we had proper ApiResponse usage, it would look like:
      // final ApiResponse<void> response = await AuthService.resetPassword(...);
      // if (response.isSuccess) { ... } else { ... }

      if (mounted) {
        await SuccessDialog.show(
          context: context,
          title: 'Password Reset Successful',
          message:
              'Your password has been reset successfully. You can now login with your new password.',
          buttonText: 'Continue to Login',
        );

        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        );
      }
    } on ApiResponse catch (apiResponse) {
      // Handle structured API error response
      if (mounted) {
        await ErrorDialog.show(
          context: context,
          title: 'Reset Failed',
          message:
              apiResponse.message ?? 'An error occurred during password reset',
        );
      }
    } catch (e) {
      // Handle generic exceptions
      if (mounted) {
        await ErrorDialog.show(
          context: context,
          title: 'Reset Failed',
          message: e.toString(),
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

  // ... rest of the methods remain the same (validatePassword, validateConfirmPassword, build methods)
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    final validationResult = Validators.validatePassword(value);
    if (validationResult != null) {
      return validationResult;
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }

    return null;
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
                const SizedBox(height: 40),
                _buildHeaderSection(),
                const SizedBox(height: 40),
                _buildPasswordInputSection(),
                const SizedBox(height: 32),
                _buildActionSection(),
                const SizedBox(height: 24),
                _buildFooterSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ... build methods remain exactly the same as previous implementation
  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.lock_reset, color: Colors.white, size: 32),
        ),
        const SizedBox(height: 24),
        Text(
          'Reset Your Password',
          style: AppTextStyles.headline2.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          'Create a new secure password for your account',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildPasswordInputSection() {
    return Column(
      children: [
        PasswordInput(
          label: 'New Password',
          controller: _newPasswordController,
          validator: _validatePassword,
        ),
        const SizedBox(height: 16),
        PasswordInput(
          label: 'Confirm Password',
          controller: _confirmPasswordController,
          validator: _validateConfirmPassword,
        ),
        if (_passwordError != null) ...[
          const SizedBox(height: 8),
          Text(
            _passwordError!,
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: 16),
        _buildPasswordRequirements(),
      ],
    );
  }

  Widget _buildPasswordRequirements() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primaryLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password Requirements:',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          _buildRequirementItem('At least 8 characters long'),
          _buildRequirementItem('One uppercase letter'),
          _buildRequirementItem('One lowercase letter'),
          _buildRequirementItem('One number'),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSection() {
    return Column(
      children: [
        CustomButton(
          label: _isLoading ? 'Resetting Password...' : 'Reset Password',
          onPressed: _isLoading ? () {} : _resetPassword,
          enabled: !_isLoading,
        ),
        if (_isLoading) ...[
          const SizedBox(height: 16),
          const CircularProgressIndicator(),
        ],
      ],
    );
  }

  Widget _buildFooterSection() {
    return Center(
      child: GestureDetector(
        onTap: _isLoading
            ? null
            : () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              },
        child: Text(
          'Back to Login',
          style: AppTextStyles.body2.copyWith(
            color: _isLoading ? AppColors.disabled : AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
