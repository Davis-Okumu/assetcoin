// ============================================================================
// FILE: views/wallet/transaction_history_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:asset_coin/config/routes.dart';

// Models
import 'package:asset_coin/models/transaction.dart';

// Controllers
import 'package:asset_coin/controllers/transaction_controller.dart';

// Widgets
import 'package:asset_coin/widgets/common/app_bar_widget.dart';
import 'package:asset_coin/widgets/cards/transaction_card.dart';
import 'package:asset_coin/widgets/common/search_bar.dart';
import 'package:asset_coin/widgets/common/filter_chip.dart';
import 'package:asset_coin/widgets/loaders/shimmer_loader.dart';
import 'package:asset_coin/widgets/empty_states/empty_transaction_state.dart';

// Utils
import 'package:asset_coin/utils/date_helper.dart';
import 'package:asset_coin/utils/formatters.dart';
import 'package:asset_coin/utils/debouncer.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';
import 'package:asset_coin/themes/text_styles.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  final TransactionController _transactionController =
      Get.find<TransactionController>();

  // Search and filter state
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(milliseconds: 500);
  String _searchQuery = '';
  String _selectedFilter = 'all';
  final List<String> _filterOptions = ['all', 'sent', 'received'];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _setupSearchListener();
  }

  Future<void> _loadInitialData() async {
    await _transactionController.fetchTransactions();
    await _transactionController.fetchStatistics();
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      _searchDebouncer.run(() {
        setState(() {
          _searchQuery = _searchController.text.trim();
          _applyFilters();
        });
      });
    });
  }

  void _applyFilters() {
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      _transactionController.filteredTransactions.value = _transactionController
          .transactions
          .where(
            (transaction) =>
                transaction.txHash.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                transaction.amount.toString().contains(_searchQuery) ||
                transaction.status.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
          )
          .toList();
    } else {
      // Apply type filter only
      _applyTypeFilter();
    }
  }

  void _applyTypeFilter() {
    // This would need the current user ID - using placeholder for now
    final currentUserId = 1; // This should come from auth controller
    _transactionController.filterTransactions(_selectedFilter, currentUserId);
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _applyTypeFilter();
  }

  Future<void> _refreshData() async {
    await _loadInitialData();
    _applyFilters();
  }

  Widget _buildSearchAndFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withOpacity(0.3)),
        ),
      ),
      child: Column(
        children: [
          // Search Bar
          SearchBarWidget(
            controller: _searchController,
            hintText: 'Search by hash, amount, or status...',
            onChanged: (value) {
              _searchDebouncer.run(() {
                setState(() {
                  _searchQuery = value;
                  _applyFilters();
                });
              });
            },
          ),
          const SizedBox(height: 12),

          // Filter Chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _filterOptions.map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChipWidget(
                    label: _getFilterLabel(filter),
                    selected: _selectedFilter == filter,
                    onSelected: () => _onFilterChanged(filter),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _getFilterLabel(String filter) {
    switch (filter) {
      case 'all':
        return 'All';
      case 'sent':
        return 'Sent';
      case 'received':
        return 'Received';
      default:
        return filter;
    }
  }

  Widget _buildStatisticsSection() {
    return Obx(() {
      final stats = _transactionController.statistics.value;
      if (stats == null) return const SizedBox();

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(20),
          border: Border(
            bottom: BorderSide(color: AppColors.border.withOpacity(0.3)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              'Total',
              stats['totalTransactions']?.toString() ?? '0',
            ),
            _buildStatItem('Sent', stats['sentCount']?.toString() ?? '0'),
            _buildStatItem(
              'Received',
              stats['receivedCount']?.toString() ?? '0',
            ),
            _buildStatItem('Pending', stats['pendingCount']?.toString() ?? '0'),
          ],
        ),
      );
    });
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.heading.copyWith(
            color: AppColors.primary,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildTransactionList() {
    return Obx(() {
      if (_transactionController.isLoading.value) {
        return _buildLoadingState();
      }

      final transactions = _transactionController.filteredTransactions;
      if (transactions.isEmpty) {
        if (_searchQuery.isNotEmpty) {
          return EmptyTransactionState(
            message: "No transactions found for \"$_searchQuery\"",
          );
        } else {
          return const EmptyTransactionState(message: "No transactions yet");
        }
      }

      return RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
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
              padding: const EdgeInsets.only(bottom: 12),
              child: TransactionCard(
                transaction: txCardTransaction,
                onTap: () {
                  _navigateToTransactionDetail(transaction);
                },
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 10,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: const ShimmerLoader(height: 80),
        );
      },
    );
  }

  TransactionStatus _mapTransactionStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'confirmed':
      case 'success':
        return TransactionStatus.completed;
      case 'pending':
        return TransactionStatus.pending;
      case 'failed':
      case 'rejected':
      case 'error':
        return TransactionStatus.failed;
      default:
        return TransactionStatus.pending;
    }
  }

  void _navigateToTransactionDetail(Transaction transaction) {
    // Navigate to transaction detail page
    // This would need a transaction detail route and page
    Get.snackbar(
      'Transaction Details',
      'Navigating to transaction ${transaction.id}',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _exportTransactions() {
    // Implement export functionality
    Get.snackbar(
      'Export',
      'Exporting transaction history...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: 'Transaction History',
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportTransactions,
            tooltip: 'Export History',
          ),
        ],
        showBackButton: true,
      ),
      body: Column(
        children: [
          // Search and Filter Section
          _buildSearchAndFilterSection(),

          // Statistics Section
          _buildStatisticsSection(),

          // Transaction List
          Expanded(child: _buildTransactionList()),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebouncer.run(() {}); // Cancel any pending search
    super.dispose();
  }
}
