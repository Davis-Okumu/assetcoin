import 'package:flutter/material.dart';
import '../../models/asset.dart';
import '../../themes/colors.dart';
import '../../themes/text_styles.dart';

class StatusBadge extends StatelessWidget {
  // FIX: StatusBadge now correctly accepts the AssetStatus enum
  final AssetStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case AssetStatus.approved:
        color = AppColors.green;
        break;
      case AssetStatus.pending:
        color = AppColors.orange;
        break;
      case AssetStatus.rejected:
        color = AppColors.red;
        break;
      case AssetStatus.tokenized:
        color = AppColors.secondary;
        break;
    }
    // Use displayName for a cleaner label
    final statusLabel = status.displayName.toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        // Using withAlpha(25) instead of deprecated withOpacity(0.1)
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusLabel,
        // Using a bold caption style for visibility
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
