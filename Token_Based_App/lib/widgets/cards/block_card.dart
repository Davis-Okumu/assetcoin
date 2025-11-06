import 'package:flutter/material.dart';
import '../../themes/colors.dart';
import '../../themes/text_styles.dart';

// Placeholder model for Block data structure
class Block {
  final int number;
  final String hash;
  final DateTime timestamp;
  final int transactionCount;

  Block({
    required this.number,
    required this.hash,
    required this.timestamp,
    required this.transactionCount,
  });
}

class BlockCard extends StatelessWidget {
  final Block block;
  final VoidCallback? onTap;

  const BlockCard({super.key, required this.block, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Block Number - Uses heading
              Text('Block #${block.number}', style: AppTextStyles.heading),
              const SizedBox(height: 4),
              // Transaction Count - Uses bodyBold
              Text(
                '${block.transactionCount} Transactions',
                style: AppTextStyles.bodyBold.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              // Hash Label - Uses caption
              Text('Block Hash:', style: AppTextStyles.caption),
              // Hash Value - Uses body
              Text(
                '${block.hash.substring(0, 10)}...${block.hash.substring(block.hash.length - 8)}',
                style: AppTextStyles.body,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Timestamp - Uses caption
              Text(
                'Mined at: ${block.timestamp.toLocal().toString().split('.')[0]}',
                style: AppTextStyles.caption.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
