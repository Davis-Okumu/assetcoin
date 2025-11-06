// ============================================================================
// FILE: views/wallet/wallet_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:asset_coin/config/routes.dart';

// Models
import 'package:asset_coin/models/wallet.dart';
import 'package:asset_coin/models/transaction.dart';
import 'package:asset_coin/models/token.dart';

// Controllers
import 'package:asset_coin/controllers/wallet_controller.dart';
import 'package:asset_coin/controllers/transaction_controller.dart';
import 'package:asset_coin/controllers/token_controller.dart';

// Services
import 'package:asset_coin/services/wallet_service.dart';

// Widgets
import 'package:asset_coin/widgets/common/app_bar_widget.dart';
import 'package:asset_coin/widgets/cards/wallet_card.dart';
import 'package:asset_coin/widgets/cards/transaction_card.dart';
import 'package:asset_coin/widgets/charts/balance_chart.dart';
import 'package:asset_coin/widgets/buttons/custom_button.dart';
import 'package:asset_coin/widgets/loaders/shimmer_loader.dart';
import 'package:asset_coin/widgets/empty_states/empty_transaction_state.dart';

// Utils
import 'package:asset_coin/utils/currency_helper.dart';
import 'package:asset_coin/utils/formatters.dart';
import 'package:asset_coin/utils/date_helper.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';
import 'package:asset_coin/themes/text_styles.dart';
import 'package:asset_coin/themes/dimensions.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage>
    with SingleTickerProviderStateMixin {
  final WalletController _walletController = Get.find<WalletController>();
  final TransactionController _transactionController =
      Get.find<TransactionController>();
  final TokenController _tokenController = Get.find<TokenController>();

  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  final int _transactionLimit = 20;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadInitialData();
    _setupScrollListener();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _walletController.fetchWallet(),
      _transactionController.fetchRecentTransactions(limit: _transactionLimit),
      _tokenController.fetchUserTokenHoldings(),
    ]);
  }

  Future<void> _refreshData() async {
    await _loadInitialData();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMoreTransactions();
      }
    });
  }

  Future<void> _loadMoreTransactions() async {
    if (!_transactionController.isLoadingMore.value) {
      await _transactionController.loadMoreTransactions(
        limit: _transactionLimit,
      );
    }
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingMedium,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.add,
            label: 'Deposit',
            onTap: () => Navigator.pushNamed(context, AppRoutes.deposit),
          ),
          _buildActionButton(
            icon: Icons.remove,
            label: 'Withdraw',
            onTap: () => Navigator.pushNamed(context, AppRoutes.withdraw),
          ),
          _buildActionButton(
            icon: Icons.arrow_upward,
            label: 'Send',
            onTap: () => Navigator.pushNamed(context, AppRoutes.send),
          ),
          _buildActionButton(
            icon: Icons.arrow_downward,
            label: 'Receive',
            onTap: () => Navigator.pushNamed(context, AppRoutes.receive),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, color: AppColors.primary),
            onPressed: onTap,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceChart() {
    return Obx(() {
      if (_walletController.isLoading.value) {
        return Container(
          height: 200,
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: const ShimmerLoader(height: 200),
        );
      }

      final transactions = _transactionController.transactions;
      if (transactions.isEmpty) {
        return Container(
          height: 200,
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: AppColors.border),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.show_chart,
                  size: 48,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 12),
                Text(
                  'No transaction data yet',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }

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
              'Balance History',
              style: AppTextStyles.heading.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            SizedBox(
              height: 150,
              child: BalanceChart(transactions: transactions),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTransactionsTab() {
    return Obx(() {
      if (_transactionController.isLoading.value) {
        return _buildTransactionsShimmer();
      }

      final transactions = _transactionController.transactions;
      if (transactions.isEmpty) {
        return const EmptyTransactionState(message: "No transactions yet");
      }

      return RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          itemCount:
              transactions.length +
              (_transactionController.isLoadingMore.value ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == transactions.length) {
              return const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final transaction = transactions[index];

            // Convert to the Transaction model expected by TransactionCard
            final txCardTransaction = Transaction(
              type: transaction.fromUserId == null
                  ? TransactionType.received
                  : TransactionType.sent,
              amount: transaction.amount.toDouble(),
              toFromAddress: transaction.txHash,
              status: _mapTransactionStatus(transaction.status),
              date: transaction.timestamp,
            );

            return Padding(
              padding: const EdgeInsets.only(
                bottom: AppDimensions.paddingSmall,
              ),
              child: TransactionCard(
                transaction: txCardTransaction,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.transactionDetail,
                    arguments: transaction.id,
                  );
                },
              ),
            );
          },
        ),
      );
    });
  }

  TransactionStatus _mapTransactionStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'confirmed':
        return TransactionStatus.completed;
      case 'pending':
        return TransactionStatus.pending;
      case 'failed':
      case 'rejected':
        return TransactionStatus.failed;
      default:
        return TransactionStatus.pending;
    }
  }

  Widget _buildTokensTab() {
    return Obx(() {
      if (_tokenController.isLoading.value) {
        return _buildTokensShimmer();
      }

      final tokenHoldings = _tokenController.tokenHoldings;
      if (tokenHoldings.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 80,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                'No token holdings yet',
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                label: 'Browse Assets',
                onPressed: () => Navigator.pushNamed(context, AppRoutes.assets),
                width: 200,
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView.builder(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          itemCount: tokenHoldings.length,
          itemBuilder: (context, index) {
            final holding = tokenHoldings[index];
            return _buildTokenHoldingCard(holding);
          },
        ),
      );
    });
  }

  Widget _buildTokenHoldingCard(TokenHolding holding) {
    final percentage = holding.calculatePercentage();
    final currentValue = holding.currentValue;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            AppRoutes.tokenDetail,
            arguments: holding.tokenId,
          );
        },
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(30),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(Icons.token, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: AppDimensions.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      holding.assetTitle ?? 'Unknown Asset',
                      style: AppTextStyles.bodyBold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${holding.amount} tokens • ${percentage.toStringAsFixed(2)}%',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyHelper.formatKES(currentValue),
                    style: AppTextStyles.bodyBold.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(holding.assetValuation / holding.totalSupply).toStringAsFixed(4)} per token',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionsShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
          child: const ShimmerLoader(height: 80),
        );
      },
    );
  }

  Widget _buildTokensShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
          child: const ShimmerLoader(height: 100),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: 'Wallet',
        centerTitle: true,
        showBackButton: false,
      ),
      body: Column(
        children: [
          // Wallet Balance Card
          Obx(() {
            final wallet = _walletController.wallet.value;
            final totalValue = _walletController.totalAssetValue.value;
            final fiatBalance = _walletController.fiatBalance.value;

            return WalletCard(
              wallet: Wallet(
                name: 'Main Wallet',
                balance: fiatBalance + totalValue,
                address: wallet?['id']?.toString() ?? 'N/A',
              ),
              onTap: () {}, // Already on wallet page
            );
          }),

          // Action Buttons
          _buildActionButtons(),

          // Balance Chart
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMedium,
            ),
            child: _buildBalanceChart(),
          ),

          const SizedBox(height: AppDimensions.paddingMedium),

          // Tab Bar
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(color: AppColors.border.withOpacity(0.3)),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              labelStyle: AppTextStyles.bodyBold,
              unselectedLabelStyle: AppTextStyles.body,
              tabs: const [
                Tab(text: 'Transactions'),
                Tab(text: 'Tokens'),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildTransactionsTab(), _buildTokensTab()],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
