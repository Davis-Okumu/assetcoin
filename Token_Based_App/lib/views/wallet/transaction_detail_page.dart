// ============================================================================
// FILE: views/wallet/transaction_detail_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:asset_coin/config/routes.dart';

// Models
import 'package:asset_coin/models/transaction.dart';

// Controllers
import 'package:asset_coin/controllers/transaction_controller.dart';
import 'package:asset_coin/controllers/auth_controller.dart';

// Widgets
import 'package:asset_coin/widgets/common/app_bar_widget.dart';
import 'package:asset_coin/widgets/cards/info_card.dart';
import 'package:asset_coin/widgets/loaders/shimmer_loader.dart';
import 'package:asset_coin/widgets/buttons/custom_button.dart';

// Utils
import 'package:asset_coin/utils/formatters.dart';
import 'package:asset_coin/utils/date_helper.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';
import 'package:asset_coin/themes/text_styles.dart';
import 'package:asset_coin/themes/dimensions.dart';

class TransactionDetailPage extends StatefulWidget {
  final int transactionId;

  const TransactionDetailPage({super.key, required this.transactionId});

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  final TransactionController _transactionController =
      Get.find<TransactionController>();
  final AuthController _authController = Get.find<AuthController>();

  Transaction? _transaction;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadTransactionDetail();
  }

  Future<void> _loadTransactionDetail() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      // Try to find transaction in existing list first
      final existingTransaction = _transactionController.transactions
          .firstWhere(
            (tx) => tx.id == widget.transactionId,
            orElse: () => Transaction(
              tokenId: 0,
              toUserId: 0,
              amount: 0,
              txHash: '',
              timestamp: DateTime.now(),
            ),
          );

      if (existingTransaction.id != null) {
        _transaction = existingTransaction;
      } else {
        // If not found, try to fetch from controller (placeholder)
        await _transactionController.getTransactionById(widget.transactionId);
        // This would typically set the transaction, but we'll use a mock for now
        _transaction = _createMockTransaction();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load transaction details: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Mock transaction data for demonstration
  Transaction _createMockTransaction() {
    return Transaction(
      id: widget.transactionId,
      tokenId: 1,
      fromUserId: 2,
      toUserId: _authController.currentUser.value?['id'] ?? 1,
      amount: 1500,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      txHash: '0x${widget.transactionId.toString().padLeft(16, '0')}abcd1234',
      status: 'completed',
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      children: [
        const ShimmerLoader(height: 120),
        const SizedBox(height: AppDimensions.paddingMedium),
        const ShimmerLoader(height: 80),
        const SizedBox(height: AppDimensions.paddingMedium),
        const ShimmerLoader(height: 100),
        const SizedBox(height: AppDimensions.paddingMedium),
        const ShimmerLoader(height: 150),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: AppDimensions.paddingMedium),
            Text(
              'Failed to Load',
              style: AppTextStyles.heading.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingSmall),
            Text(
              _errorMessage,
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.paddingLarge),
            CustomButton(
              label: 'Try Again',
              onPressed: _loadTransactionDetail,
              width: 200,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionOverview() {
    if (_transaction == null) return const SizedBox();

    final isReceived =
        _transaction!.fromUserId != null &&
        _transaction!.toUserId ==
            (_authController.currentUser.value?['id'] ?? 0);
    final amountColor = isReceived ? AppColors.success : AppColors.error;
    final amountPrefix = isReceived ? '+' : '-';

    return InfoCard(
      title: 'Transaction Overview',
      child: Column(
        children: [
          // Amount
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$amountPrefix${_transaction!.amount}',
                style: AppTextStyles.headline2.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'tokens',
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingMedium),

          // Status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getStatusColor(_transaction!.status).withAlpha(30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _transaction!.status.toUpperCase(),
              style: AppTextStyles.caption.copyWith(
                color: _getStatusColor(_transaction!.status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingMedium),

          // Type
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isReceived ? Icons.arrow_downward : Icons.arrow_upward,
                color: amountColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isReceived ? 'Received' : 'Sent',
                style: AppTextStyles.bodyBold.copyWith(color: amountColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionDetails() {
    if (_transaction == null) return const SizedBox();

    return InfoCard(
      title: 'Transaction Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('Transaction Hash', _transaction!.txHash),
          const SizedBox(height: AppDimensions.paddingSmall),
          _buildDetailRow(
            'Date & Time',
            Formatters.formatDate(
              _transaction!.timestamp,
              pattern: 'MMM dd, yyyy - HH:mm:ss',
            ),
          ),
          const SizedBox(height: AppDimensions.paddingSmall),
          _buildDetailRow('Token ID', _transaction!.tokenId.toString()),
          const SizedBox(height: AppDimensions.paddingSmall),
          if (_transaction!.fromUserId != null)
            _buildDetailRow(
              'From User ID',
              _transaction!.fromUserId.toString(),
            ),
          _buildDetailRow('To User ID', _transaction!.toUserId.toString()),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyles.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTimeline() {
    return InfoCard(
      title: 'Status Timeline',
      child: Column(
        children: [
          _buildTimelineItem(
            'Transaction Created',
            _transaction?.timestamp ?? DateTime.now(),
            isCompleted: true,
          ),
          _buildTimelineItem(
            'Block Confirmation',
            _transaction?.timestamp.add(const Duration(minutes: 2)) ??
                DateTime.now(),
            isCompleted: _transaction?.status == 'completed',
          ),
          _buildTimelineItem(
            'Transaction Completed',
            _transaction?.timestamp.add(const Duration(minutes: 5)) ??
                DateTime.now(),
            isCompleted: _transaction?.status == 'completed',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    DateTime time, {
    bool isCompleted = false,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline dot and line
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.success
                    : AppColors.textSecondary,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: AppColors.border,
                margin: const EdgeInsets.only(top: 4),
              ),
          ],
        ),
        const SizedBox(width: 12),

        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isCompleted
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                Formatters.formatDate(time, pattern: 'MMM dd, HH:mm'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Row(
        children: [
          Expanded(
            child: CustomButton(
              label: 'View on Explorer',
              onPressed: _viewOnExplorer,
              outline: true,
            ),
          ),
          const SizedBox(width: AppDimensions.paddingMedium),
          Expanded(
            child: CustomButton(
              label: 'Share Receipt',
              onPressed: _shareReceipt,
            ),
          ),
        ],
      ),
    );
  }

  void _viewOnExplorer() {
    if (_transaction != null) {
      Get.snackbar(
        'Block Explorer',
        'Opening transaction ${_transaction!.txHash} in explorer...',
        snackPosition: SnackPosition.BOTTOM,
      );
      // In a real app, this would open a webview or external browser
    }
  }

  void _shareReceipt() {
    if (_transaction != null) {
      Get.snackbar(
        'Share',
        'Sharing transaction receipt...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
      // In a real app, this would share transaction details
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'confirmed':
      case 'success':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'failed':
      case 'rejected':
      case 'error':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: 'Transaction Details',
        centerTitle: true,
        showBackButton: true,
      ),
      body: _isLoading
          ? _buildLoadingState()
          : _errorMessage.isNotEmpty
          ? _buildErrorState()
          : _transaction == null
          ? _buildErrorState()
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                    child: Column(
                      children: [
                        _buildTransactionOverview(),
                        const SizedBox(height: AppDimensions.paddingMedium),
                        _buildTransactionDetails(),
                        const SizedBox(height: AppDimensions.paddingMedium),
                        _buildStatusTimeline(),
                      ],
                    ),
                  ),
                ),
                _buildActionButtons(),
              ],
            ),
    );
  }
}
