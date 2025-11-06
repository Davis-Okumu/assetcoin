// ============================================================================
// FILE: views/auth/otp_verification_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

// Config
import 'package:Asset_Coin/config/routes.dart';
import 'package:Asset_Coin/config/constants.dart';

// Models
import 'package:Asset_Coin/models/api_response.dart';

// Controllers
import 'package:Asset_Coin/controllers/auth_controller.dart';

// Services
import 'package:Asset_Coin/services/auth_service.dart';

// Widgets
import 'package:Asset_Coin/widgets/forms/number_input.dart';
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

class OtpVerificationPage extends StatefulWidget {
  final String identifier;
  final String purpose;

  const OtpVerificationPage({
    super.key,
    required this.identifier,
    required this.purpose,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final AuthController _authController = Get.find<AuthController>();
  final List<TextEditingController> _otpControllers = List.generate(
    AppConstants.otpLength,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    AppConstants.otpLength,
    (index) => FocusNode(),
  );
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _countdown = 60;
  bool _canResend = false;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    _setupOtpListeners();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  void _setupOtpListeners() {
    for (int i = 0; i < AppConstants.otpLength; i++) {
      _otpControllers[i].addListener(() {
        if (_otpControllers[i].text.isNotEmpty &&
            i < AppConstants.otpLength - 1) {
          _focusNodes[i + 1].requestFocus();
        }
        _checkAutoSubmit();
      });
    }
  }

  void _checkAutoSubmit() {
    final otpCode = _getOtpCode();
    if (otpCode.length == AppConstants.otpLength) {
      _handleVerification();
    }
  }

  String _getOtpCode() {
    return _otpControllers.map((controller) => controller.text).join();
  }

  Future<void> _handleVerification() async {
    final otpCode = _getOtpCode();

    if (otpCode.length != AppConstants.otpLength) {
      ErrorDialog.show(
        context: context,
        title: 'Invalid Code',
        message:
            'Please enter the complete ${AppConstants.otpLength}-digit code.',
      );
      return;
    }

    final success = await _authController.verifyOtp(widget.identifier, otpCode);

    if (success && mounted) {
      SuccessDialog.show(
        context: context,
        title: 'Verification Successful',
        message: 'Your account has been verified successfully!',
      );

      if (widget.purpose == 'signup') {
        Get.offAllNamed(AppRoutes.home);
      } else {
        Get.offAllNamed(AppRoutes.login);
      }
    }
  }

  Future<void> _handleResendOtp() async {
    if (!_canResend) return;

    final success = await _authController.sendOTP(widget.identifier);

    if (success && mounted) {
      setState(() {
        _countdown = 60;
        _canResend = false;
      });

      // Clear OTP fields
      for (final controller in _otpControllers) {
        controller.clear();
      }

      _focusNodes[0].requestFocus();
      _startCountdown();
    }
  }

  void _navigateBack() {
    Get.back();
  }

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    _timer.cancel();
    super.dispose();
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
                const SizedBox(height: 20),

                // Back Button
                IconButton(
                  onPressed: _navigateBack,
                  icon: const Icon(Icons.arrow_back_ios),
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),

                const SizedBox(height: 40),

                // Header Section
                _buildHeaderSection(),

                const SizedBox(height: 32),

                // OTP Input Section
                _buildOtpInputSection(),

                const SizedBox(height: 32),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 24),

                // Resend Section
                _buildResendSection(),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Verify Your Account',
          style: AppTextStyles.headline1.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter the ${AppConstants.otpLength}-digit code sent to',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          widget.identifier,
          style: AppTextStyles.bodyBold.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        Text(
          'The code will expire in ${AppConstants.otpExpiryMinutes} minutes',
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildOtpInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Verification Code',
          style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),

        // OTP Input Fields
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(AppConstants.otpLength, (index) {
            return SizedBox(
              width: 50,
              child: TextFormField(
                controller: _otpControllers[index],
                focusNode: _focusNodes[index],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 1,
                style: AppTextStyles.headline3.copyWith(
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                onChanged: (value) {
                  if (value.isNotEmpty && index < AppConstants.otpLength - 1) {
                    _focusNodes[index + 1].requestFocus();
                  }
                  if (value.isEmpty && index > 0) {
                    _focusNodes[index - 1].requestFocus();
                  }
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Verify Button
        Obx(
          () => LoadingButton(
            label: 'Verify Code',
            isLoading: _authController.isLoading.value,
            onPressed: _handleVerification,
          ),
        ),
      ],
    );
  }

  Widget _buildResendSection() {
    return Center(
      child: Column(
        children: [
          Text(
            "Didn't receive the code?",
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          if (!_canResend) ...[
            Text(
              'Resend code in $_countdown seconds',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ] else ...[
            GestureDetector(
              onTap: _handleResendOtp,
              child: Text(
                'Resend Code',
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
