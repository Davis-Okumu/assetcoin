// ============================================================================
// FILE: views/home/news_feed_widget.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Models
import 'package:asset_coin/models/notification_model.dart';
import 'package:asset_coin/models/asset.dart';
import 'package:asset_coin/models/wallet.dart';

// Controllers
import 'package:asset_coin/controllers/notification_controller.dart';
import 'package:asset_coin/controllers/asset_controller.dart';
import 'package:asset_coin/controllers/wallet_controller.dart';

// Services
import 'package:asset_coin/services/notification_service.dart';

// Widgets
import 'package:asset_coin/widgets/loaders/shimmer_loader.dart';

// Utils
import 'package:asset_coin/utils/formatters.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';
import 'package:asset_coin/themes/text_styles.dart';
import 'package:asset_coin/themes/dimensions.dart';

class NewsFeedWidget extends StatefulWidget {
  final int? itemCount;
  final bool showHeader;
  final VoidCallback? onViewAll;

  const NewsFeedWidget({
    super.key,
    this.itemCount,
    this.showHeader = true,
    this.onViewAll,
  });

  @override
  State<NewsFeedWidget> createState() => _NewsFeedWidgetState();
}

class _NewsFeedWidgetState extends State<NewsFeedWidget> {
  final NotificationController _notificationController =
      Get.find<NotificationController>();
  final AssetController _assetController = Get.find<AssetController>();
  final WalletController _walletController = Get.find<WalletController>();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _notificationController.fetchNotifications();
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  void _handleNotificationTap(NotificationModel notification) {
    _notificationController.markAsViewed(notification.id!);

    // Handle different notification types with specific actions
    switch (notification.type) {
      case NotificationType.trading:
        // Navigate to trading page
        Get.toNamed('/trading');
        break;
      case NotificationType.wallet:
        // Navigate to wallet page
        Get.toNamed('/wallet');
        break;
      case NotificationType.system:
      default:
        // Show notification details or stay on current page
        _showNotificationDetails(notification);
        break;
    }
  }

  void _showNotificationDetails(NotificationModel notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          notification.type.displayName,
          style: AppTextStyles.heading,
        ),
        content: Text(notification.message, style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: AppTextStyles.body2),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.system:
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(30),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.info_outline, size: 16, color: AppColors.primary),
        );
      case NotificationType.trading:
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.secondary.withAlpha(30),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.trending_up, size: 16, color: AppColors.secondary),
        );
      case NotificationType.wallet:
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.blue.withAlpha(30),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.account_balance_wallet,
            size: 16,
            color: Colors.blue,
          ),
        );
    }
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    final isNew = notification.isNew;

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        side: isNew
            ? BorderSide(color: AppColors.primary.withAlpha(80))
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _handleNotificationTap(notification),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            color: isNew ? AppColors.primary.withAlpha(10) : Colors.transparent,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNotificationIcon(notification.type),
              const SizedBox(width: AppDimensions.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.message,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: isNew ? FontWeight.w600 : FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.formattedTime,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isNew)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMarketUpdateItem() {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.show_chart,
                size: 16,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: AppDimensions.paddingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Market Update',
                    style: AppTextStyles.bodyBold.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Token trading volume increased by 15% today',
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Just now',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetUpdateItem() {
    return Obx(() {
      final assets = _assetController.getUserAssets();
      if (assets.isEmpty) return const SizedBox();

      // Get the most recent asset
      final recentAsset = assets.first;

      String statusMessage;
      Color statusColor;

      switch (recentAsset.status) {
        case AssetStatus.pending:
          statusMessage = '${recentAsset.title} is under review';
          statusColor = AppColors.orange;
          break;
        case AssetStatus.approved:
          statusMessage = '${recentAsset.title} has been approved';
          statusColor = AppColors.green;
          break;
        case AssetStatus.tokenized:
          statusMessage = '${recentAsset.title} has been tokenized';
          statusColor = AppColors.primary;
          break;
        case AssetStatus.rejected:
          statusMessage = '${recentAsset.title} needs revision';
          statusColor = AppColors.red;
          break;
      }

      return Card(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.landscape, size: 16, color: statusColor),
              ),
              const SizedBox(width: AppDimensions.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Asset Update',
                      style: AppTextStyles.bodyBold.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusMessage,
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.formatDate(
                        recentAsset.updatedAt,
                        pattern: 'MMM dd, HH:mm',
                      ),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildWalletUpdateItem() {
    return Obx(() {
      final wallet = _walletController.wallet.value;
      if (wallet == null) return const SizedBox();

      final recentTransactions = _walletController.transactions
          .take(1)
          .toList();
      if (recentTransactions.isEmpty) return const SizedBox();

      final transaction = recentTransactions.first;
      final isCredit =
          transaction['type'] == 'deposit' ||
          transaction['type'] == 'token_sale';
      final amount = transaction['amount']?.toDouble() ?? 0.0;

      return Card(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isCredit
                      ? Colors.green.withAlpha(30)
                      : Colors.orange.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                  size: 16,
                  color: isCredit ? Colors.green : Colors.orange,
                ),
              ),
              const SizedBox(width: AppDimensions.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCredit ? 'Funds Received' : 'Payment Sent',
                      style: AppTextStyles.bodyBold.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${isCredit ? '+' : '-'} KSh ${amount.toStringAsFixed(2)}',
                      style: AppTextStyles.body2.copyWith(
                        color: isCredit ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.formatDate(
                        DateTime.parse(transaction['createdAt']),
                        pattern: 'MMM dd, HH:mm',
                      ),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  List<Widget> _buildFeedItems(List<NotificationModel> notifications) {
    final List<Widget> items = [];

    // Add system-generated updates first
    final walletUpdate = _buildWalletUpdateItem();
    if (walletUpdate != const SizedBox()) {
      items.add(walletUpdate);
    }

    final assetUpdate = _buildAssetUpdateItem();
    if (assetUpdate != const SizedBox()) {
      items.add(assetUpdate);
    }

    // Add market update
    items.add(_buildMarketUpdateItem());

    // Add actual notifications
    for (final notification in notifications) {
      items.add(_buildNotificationItem(notification));
    }

    return items;
  }

  Widget _buildLoadingShimmer() {
    return Column(
      children: List.generate(
        widget.itemCount ?? 5,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
          child: const ShimmerLoader(height: 80),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.notifications_none,
            size: 48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppDimensions.paddingMedium),
          Text(
            'No updates yet',
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.paddingSmall),
          Text(
            'Your recent activity, notifications, and market updates will appear here',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeader)
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'News & Updates',
                  style: AppTextStyles.heading.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (widget.onViewAll != null)
                  TextButton(
                    onPressed: widget.onViewAll,
                    child: Text(
                      'View All',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Obx(() {
          if (_notificationController.isLoading.value) {
            return _buildLoadingShimmer();
          }

          final notifications = _notificationController.notifications;
          final notificationModels = notifications
              .map((n) => NotificationModel.fromJson(n))
              .toList();

          final displayedItems = widget.itemCount != null
              ? notificationModels.take(widget.itemCount!).toList()
              : notificationModels;

          if (displayedItems.isEmpty &&
              _assetController.assets.isEmpty &&
              _walletController.transactions.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _buildFeedItems(displayedItems).length,
              itemBuilder: (context, index) {
                final items = _buildFeedItems(displayedItems);
                return items[index];
              },
            ),
          );
        }),
      ],
    );
  }
}
