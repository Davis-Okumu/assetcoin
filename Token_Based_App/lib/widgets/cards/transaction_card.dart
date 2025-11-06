import 'package:flutter/material.dart';
import '../../themes/colors.dart';
import '../../themes/text_styles.dart';

// Placeholder model for Transaction data structure
enum TransactionType { sent, received }

enum TransactionStatus { pending, completed, failed }

class Transaction {
  final TransactionType type;
  final double amount;
  final String toFromAddress;
  final TransactionStatus status;
  final DateTime date;

  Transaction({
    required this.type,
    required this.amount,
    required this.toFromAddress,
    required this.status,
    required this.date,
  });
}

class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;

  const TransactionCard({super.key, required this.transaction, this.onTap});

  @override
  Widget build(BuildContext context) {
    // Determine color and icon based on transaction type and status
    final isReceived = transaction.type == TransactionType.received;
    final amountColor = isReceived ? AppColors.green : AppColors.red;
    final icon = isReceived ? Icons.arrow_downward : Icons.arrow_upward;

    // Determine status badge color
    Color statusColor;
    switch (transaction.status) {
      case TransactionStatus.completed:
        statusColor = AppColors.green;
        break;
      case TransactionStatus.pending:
        statusColor = AppColors.orange;
        break;
      case TransactionStatus.failed:
        statusColor = AppColors.red;
        break;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: AppColors.lightGrey,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: amountColor.withAlpha(50),
                child: Icon(icon, color: amountColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Address - Uses heading (trimmed)
                    Text(
                      '${transaction.toFromAddress.substring(0, 6)}...${transaction.toFromAddress.substring(transaction.toFromAddress.length - 4)}',
                      style: AppTextStyles.heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    // Date/Time - Uses caption
                    Text(
                      transaction.date.toLocal().toString().split('.')[0],
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Amount - Uses bodyBold
                  Text(
                    '${isReceived ? '+' : '-'} \$${transaction.amount.toStringAsFixed(2)}',
                    style: AppTextStyles.bodyBold.copyWith(color: amountColor),
                  ),
                  const SizedBox(height: 4),
                  // Status - Uses caption
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      transaction.status.name.toUpperCase(),
                      style: AppTextStyles.caption.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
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
}
