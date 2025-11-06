// ============================================================================
// FILE: views/wallet/deposit_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:asset_coin/config/routes.dart';
import 'package:asset_coin/config/constants.dart';

// Models
import 'package:asset_coin/models/wallet.dart';
import 'package:asset_coin/models/api_response.dart';

// Controllers
import 'package:asset_coin/controllers/wallet_controller.dart';

// Services
import 'package:asset_coin/services/wallet_service.dart';

// Widgets
import 'package:asset_coin/widgets/common/app_bar_widget.dart';
import 'package:asset_coin/widgets/forms/number_input.dart';
import 'package:asset_coin/widgets/buttons/custom_button.dart';
import 'package:asset_coin/widgets/buttons/loading_button.dart';
import 'package:asset_coin/widgets/dialogs/confirmation_dialog.dart';
import 'package:asset_coin/widgets/dialogs/success_dialog.dart';
import 'package:asset_coin/widgets/dialogs/error_dialog.dart';

// Utils
import 'package:asset_coin/utils/validators.dart';
import 'package:asset_coin/utils/currency_helper.dart';
import 'package:asset_coin/utils/formatters.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';
import 'package:asset_coin/themes/text_styles.dart';

class DepositPage extends StatefulWidget {
  const DepositPage({super.key});

  @override
  State<DepositPage> createState() => _DepositPageState();
}

class _DepositPageState extends State<DepositPage> {
  final WalletController _walletController = Get.find<WalletController>();

  // Form state
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String _selectedPaymentMethod = 'Mobile Money';
  bool _acceptTerms = false;
  bool _isProcessing = false;

  // Available payment methods
  final List<String> _paymentMethods = ['Mobile Money', 'Bank Transfer'];

  // Quick amount presets
  final List<double> _amountPresets = [500, 1000, 5000, 10000];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _walletController.fetchWallet();
  }

  Future<void> _processDeposit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      Get.snackbar(
        'Terms Required',
        'Please accept the terms and conditions',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.warning,
      );
      return;
    }

    // Show confirmation dialog
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Confirm Deposit',
      message:
          'Deposit ${CurrencyHelper.formatKES(double.parse(_amountController.text))} via $_selectedPaymentMethod?',
      confirmText: 'Confirm',
      cancelText: 'Cancel',
    );

    if (confirmed != true) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final amount = double.parse(_amountController.text);
      final success = await _walletController.depositFiat(amount);

      if (success) {
        _showSuccessDialog(amount);
      } else {
        _showErrorDialog('Deposit failed. Please try again.');
      }
    } catch (e) {
      _showErrorDialog('An error occurred: $e');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _showSuccessDialog(double amount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success),
            const SizedBox(width: 8),
            Text('Deposit Successful', style: AppTextStyles.heading),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your deposit has been processed successfully.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Amount:', style: AppTextStyles.caption),
                  Text(
                    CurrencyHelper.formatKES(amount),
                    style: AppTextStyles.bodyBold,
                  ),
                  const SizedBox(height: 8),
                  Text('Method:', style: AppTextStyles.caption),
                  Text(_selectedPaymentMethod, style: AppTextStyles.body),
                  const SizedBox(height: 8),
                  Text('Status:', style: AppTextStyles.caption),
                  Text(
                    'Completed',
                    style: AppTextStyles.bodyBold.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          CustomButton(
            label: 'Back to Wallet',
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to wallet
            },
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.error),
            const SizedBox(width: 8),
            Text('Deposit Failed', style: AppTextStyles.heading),
          ],
        ),
        content: Text(message, style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          CustomButton(
            label: 'Try Again',
            onPressed: () {
              Navigator.pop(context);
              _processDeposit();
            },
          ),
        ],
      ),
    );
  }

  void _onAmountPresetSelected(double amount) {
    _amountController.text = amount.toStringAsFixed(0);
  }

  String? _validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an amount';
    }

    final amount = double.tryParse(value);
    if (amount == null) {
      return 'Please enter a valid number';
    }

    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }

    if (amount < 10) {
      return 'Minimum deposit is KES 10';
    }

    if (amount > 1000000) {
      return 'Maximum deposit is KES 1,000,000';
    }

    return null;
  }

  Widget _buildBalanceInfo() {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Balance',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _walletController.formattedFiatBalance,
                  style: AppTextStyles.heading.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            Icon(
              Icons.account_balance_wallet,
              color: AppColors.primary,
              size: 32,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Deposit Amount',
          style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        NumberInput(
          label: 'Enter amount (KES)',
          controller: _amountController,
          validator: _validateAmount,
        ),
        const SizedBox(height: 16),

        // Quick amount buttons
        Text(
          'Quick Amounts',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _amountPresets.map((amount) {
            return ActionChip(
              label: Text(CurrencyHelper.formatKES(amount)),
              onPressed: () => _onAmountPresetSelected(amount),
              backgroundColor: AppColors.surface,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        ..._paymentMethods.map((method) {
          return Card(
            elevation: 1,
            child: RadioListTile<String>(
              title: Row(
                children: [
                  _getPaymentMethodIcon(method),
                  const SizedBox(width: 12),
                  Text(method, style: AppTextStyles.body),
                ],
              ),
              value: method,
              groupValue: _selectedPaymentMethod,
              onChanged: (value) {
                setState(() {
                  _selectedPaymentMethod = value!;
                });
              },
            ),
          );
        }).toList(),

        // Payment method details
        if (_selectedPaymentMethod == 'Mobile Money')
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mobile Money Instructions',
                  style: AppTextStyles.bodyBold,
                ),
                const SizedBox(height: 8),
                Text(
                  '1. Enter your phone number when prompted\n'
                  '2. Confirm the transaction on your phone\n'
                  '3. Funds will be added instantly',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'Mobile Money':
        return Icon(Icons.phone_android, color: AppColors.primary);
      case 'Bank Transfer':
        return Icon(Icons.account_balance, color: AppColors.primary);
      default:
        return Icon(Icons.payment, color: AppColors.primary);
    }
  }

  Widget _buildTermsAndConditions() {
    return Card(
      child: CheckboxListTile(
        title: Text(
          'I agree to the terms and conditions',
          style: AppTextStyles.body,
        ),
        subtitle: GestureDetector(
          onTap: () {
            // Navigate to terms page
            Get.snackbar(
              'Terms & Conditions',
              'Opening terms and conditions...',
              snackPosition: SnackPosition.BOTTOM,
            );
          },
          child: Text(
            'View terms and conditions',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        value: _acceptTerms,
        onChanged: (value) {
          setState(() {
            _acceptTerms = value ?? false;
          });
        },
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }

  Widget _buildFeeInformation() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fee Information', style: AppTextStyles.bodyBold),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Processing Fee', style: AppTextStyles.caption),
              Text('KES 0.00', style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Estimated Arrival', style: AppTextStyles.caption),
              Text('Instant', style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: 'Deposit Funds',
        centerTitle: true,
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Balance
              _buildBalanceInfo(),
              const SizedBox(height: 24),

              // Amount Input
              _buildAmountInput(),
              const SizedBox(height: 24),

              // Payment Method
              _buildPaymentMethodSelection(),
              const SizedBox(height: 24),

              // Fee Information
              _buildFeeInformation(),
              const SizedBox(height: 24),

              // Terms and Conditions
              _buildTermsAndConditions(),
              const SizedBox(height: 24),

              // Deposit Button
              LoadingButton(
                label: 'Deposit Funds',
                isLoading: _isProcessing,
                onPressed: _processDeposit,
              ),
              const SizedBox(height: 16),

              // Cancel Button
              CustomButton(
                label: 'Cancel',
                onPressed: () => Navigator.pop(context),
                outline: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
