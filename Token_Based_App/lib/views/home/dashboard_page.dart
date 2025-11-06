// ============================================================================
// FILE: views/home/dashboard_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:asset_coin/config/routes.dart';
import 'package:asset_coin/config/constants.dart';

// Models
import 'package:asset_coin/models/user.dart';
import 'package:asset_coin/models/asset.dart';
import 'package:asset_coin/models/wallet.dart';
import 'package:asset_coin/models/transaction.dart';
import 'package:asset_coin/models/notification_model.dart';

// Controllers
import 'package:asset_coin/controllers/auth_controller.dart';
import 'package:asset_coin/controllers/asset_controller.dart';
import 'package:asset_coin/controllers/wallet_controller.dart';
import 'package:asset_coin/controllers/transaction_controller.dart';
import 'package:asset_coin/controllers/notification_controller.dart';

// Widgets
import 'package:asset_coin/widgets/charts/balance_chart.dart';
import 'package:asset_coin/widgets/charts/asset_distribution_chart.dart';
import 'package:asset_coin/widgets/cards/asset_card.dart';
import 'package:asset_coin/widgets/cards/wallet_card.dart';
import 'package:asset_coin/widgets/loaders/shimmer_loader.dart';
import 'package:asset_coin/widgets/common/app_bar_widget.dart';
import 'package:asset_coin/widgets/common/refresh_indicator.dart';

// Utils
import 'package:asset_coin/utils/formatters.dart';
import 'package:asset_coin/utils/currency_helper.dart';
import 'package:asset_coin/utils/date_helper.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';
import 'package:asset_coin/themes/text_styles.dart';
import 'package:asset_coin/themes/dimensions.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final AuthController _authController = Get.find<AuthController>();
  final AssetController _assetController = Get.find<AssetController>();
  final WalletController _walletController = Get.find<WalletController>();
  final TransactionController _transactionController =
      Get.find<TransactionController>();
  final NotificationController _notificationController =
      Get.find<NotificationController>();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _assetController.fetchUserAssets(),
      _walletController.fetchWallet(),
      _transactionController.fetchRecentTransactions(),
      _notificationController.fetchNotifications(),
      _notificationController.fetchUnreadCount(),
    ]);
  }

  Future<void> _refreshData() async {
    await _loadInitialData();
  }

  Widget _buildNotificationIcon() {
    return Obx(() {
      final unreadCount = _notificationController.unreadCount.value;

      return Stack(
        children: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.notifications);
            },
          ),
          if (unreadCount > 0)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  unreadCount > 9 ? '9+' : unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: 'Dashboard',
        centerTitle: true,
        actions: [_buildNotificationIcon()],
        showBackButton: false,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Column(
            children: [
              // Welcome Banner Section
              _buildWelcomeBanner(),
              const SizedBox(height: AppDimensions.spacingLarge),

              // Portfolio Charts Section
              _buildPortfolioCharts(),
              const SizedBox(height: AppDimensions.spacingLarge),

              // Quick Actions Grid
              _buildQuickActions(),
              const SizedBox(height: AppDimensions.spacingLarge),

              // Portfolio Summary Section
              _buildPortfolioSummary(),
              const SizedBox(height: AppDimensions.spacingLarge),

              // Asset Distribution Section
              _buildAssetDistribution(),
              const SizedBox(height: AppDimensions.spacingLarge),

              // My Assets Section
              _buildMyAssets(),
              const SizedBox(height: AppDimensions.spacingLarge),

              // Recent Activity Section
              _buildRecentActivity(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return Obx(() {
      final user = _authController.currentUser.value;
      final userName = user?['firstName'] ?? 'User';
      final userKycStatus = user?['kycStatus'] ?? 'pending';

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary.withAlpha(200), AppColors.primary],
          ),
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, $userName! 👋',
                        style: AppTextStyles.headline3.copyWith(
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingSmall),
                      if (userKycStatus != 'verified')
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withAlpha(40),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 16,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Complete KYC to trade',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (user?['profileImage'] == null)
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.textOnPrimary.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: AppColors.textOnPrimary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPortfolioCharts() {
    return Column(
      children: [
        // Balance Chart
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Portfolio Performance',
                style: AppTextStyles.heading.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingMedium),
              SizedBox(
                height: 200,
                child: BalanceChart(
                  transactions: _transactionController.transactions,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.paddingMedium),

        // Asset Distribution Chart
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Asset Distribution',
                style: AppTextStyles.heading.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingMedium),
              SizedBox(
                height: 200,
                child: AssetDistributionChart(
                  assets: _assetController.filteredAssets
                      .map((assetData) => Asset.fromJson(assetData))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppDimensions.paddingMedium),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          crossAxisSpacing: AppDimensions.paddingSmall,
          mainAxisSpacing: AppDimensions.paddingSmall,
          children: [
            _buildQuickActionItem(
              icon: Icons.account_balance_wallet,
              title: 'Wallet',
              color: AppColors.primary,
              route: AppRoutes.wallet,
            ),
            _buildQuickActionItem(
              icon: Icons.trending_up,
              title: 'Trade',
              color: AppColors.secondary,
              route: AppRoutes.trading,
            ),
            _buildQuickActionItem(
              icon: Icons.landscape,
              title: 'Assets',
              color: Colors.blue,
              route: AppRoutes.assets,
            ),
            _buildQuickActionItem(
              icon: Icons.add_circle_outline,
              title: 'List Asset',
              color: Colors.green,
              route: AppRoutes.assetUpload,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required String title,
    required Color color,
    required String route,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.paddingSmall),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPortfolioSummary() {
    return Obx(() {
      final wallet = _walletController.wallet.value;
      final totalValue = _walletController.totalAssetValue.value;
      final fiatBalance = _walletController.fiatBalance.value;

      return WalletCard(
        wallet: Wallet(
          name: 'Main Wallet',
          balance: fiatBalance + totalValue,
          address: wallet?['id']?.toString() ?? 'N/A',
        ),
        onTap: () => Navigator.pushNamed(context, AppRoutes.wallet),
      );
    });
  }

  Widget _buildAssetDistribution() {
    return Obx(() {
      final assets = _assetController.filteredAssets;

      if (_assetController.isLoading.value) {
        return Container(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: AppColors.border),
          ),
          child: const ShimmerLoader(height: 120),
        );
      }

      if (assets.isEmpty) {
        return _buildEmptyState(
          icon: Icons.pie_chart_outline,
          message: 'No assets to display distribution',
          actionText: 'Add Assets',
          onAction: () => Navigator.pushNamed(context, AppRoutes.assetUpload),
        );
      }

      // Calculate total value for percentages
      final totalValue = assets.fold<double>(0, (sum, asset) {
        final assetObj = Asset.fromJson(asset);
        return sum + (assetObj.currentPrice * assetObj.quantity);
      });

      return Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Portfolio Allocation',
              style: AppTextStyles.heading.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            ...assets.take(3).map((assetData) {
              final asset = Asset.fromJson(assetData);
              final assetValue = asset.currentPrice * asset.quantity;
              final percentage = totalValue > 0
                  ? (assetValue / totalValue * 100)
                  : 0;

              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.landscape, color: AppColors.primary),
                ),
                title: Text(asset.name, style: AppTextStyles.body),
                subtitle: Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: AppTextStyles.caption,
                ),
                trailing: Text(
                  CurrencyHelper.formatKES(assetValue),
                  style: AppTextStyles.bodyBold,
                ),
              );
            }).toList(),

            if (assets.length > 3)
              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.assets),
                child: Text(
                  'View All ${assets.length} Assets',
                  style: AppTextStyles.body2.copyWith(color: AppColors.primary),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildMyAssets() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Assets',
              style: AppTextStyles.heading.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.assets),
              child: Text(
                'View All',
                style: AppTextStyles.body2.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingMedium),
        Obx(() {
          if (_assetController.isLoading.value) {
            return _buildAssetsShimmer();
          }

          final assets = _assetController.filteredAssets.take(3).toList();
          if (assets.isEmpty) {
            return _buildEmptyState(
              icon: Icons.landscape_outlined,
              message: 'No assets yet',
              actionText: 'List Your First Asset',
              onAction: () =>
                  Navigator.pushNamed(context, AppRoutes.assetUpload),
            );
          }

          return Column(
            children: assets.map((assetData) {
              final asset = Asset.fromJson(assetData);
              return AssetCard(
                asset: asset,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.assetDetail,
                    arguments: asset.id,
                  );
                },
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  Widget _buildAssetsShimmer() {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
          child: const ShimmerLoader(height: 100),
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: AppTextStyles.heading.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.transactionHistory),
              child: Text(
                'View All',
                style: AppTextStyles.body2.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingMedium),
        Obx(() {
          final transactions = _transactionController.transactions
              .take(5)
              .toList();
          if (transactions.isEmpty) {
            return _buildEmptyState(
              icon: Icons.receipt_long_outlined,
              message: 'No transactions yet',
              actionText: 'Make Your First Trade',
              onAction: () => Navigator.pushNamed(context, AppRoutes.trading),
            );
          }

          return Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: transactions.map((transaction) {
                final isCredit =
                    transaction.type == 'deposit' ||
                    transaction.type == 'token_sale';
                final amount = transaction.amount;
                final description = transaction.description ?? 'Transaction';
                final createdAt = transaction.createdAt;

                return ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isCredit
                          ? AppColors.success.withAlpha(30)
                          : AppColors.error.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isCredit ? AppColors.success : AppColors.error,
                      size: 16,
                    ),
                  ),
                  title: Text(
                    description,
                    style: AppTextStyles.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    Formatters.formatDate(createdAt, pattern: 'MMM dd, HH:mm'),
                    style: AppTextStyles.caption,
                  ),
                  trailing: Text(
                    '${isCredit ? '+' : '-'} ${CurrencyHelper.formatKES(amount)}',
                    style: AppTextStyles.bodyBold.copyWith(
                      color: isCredit ? AppColors.success : AppColors.error,
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: AppDimensions.paddingMedium),
          Text(
            message,
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
          if (actionText != null && onAction != null) ...[
            const SizedBox(height: AppDimensions.paddingMedium),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
              ),
              child: Text(actionText),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
