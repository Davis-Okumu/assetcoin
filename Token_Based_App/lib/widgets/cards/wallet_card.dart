import 'package:flutter/material.dart';
import '../../themes/colors.dart';
import '../../themes/text_styles.dart';

// Placeholder model for Wallet data structure
class Wallet {
  final String name;
  final double balance;
  final String address;

  Wallet({required this.name, required this.balance, required this.address});
}

class WalletCard extends StatelessWidget {
  final Wallet wallet;
  final VoidCallback? onTap;

  const WalletCard({super.key, required this.wallet, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.primary,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wallet Name - Uses subHeading (but white color)
              Text(
                wallet.name,
                style: AppTextStyles.subHeading.copyWith(
                  color: AppColors.textOnPrimary.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              // Balance Label - Uses caption (white color)
              Text(
                'Current Balance',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textOnPrimary.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 4),
              // Balance Value - Uses headline2 (white color)
              Text(
                '\$${wallet.balance.toStringAsFixed(2)}',
                style: AppTextStyles.headline2.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Address Label - Uses caption (white color)
                  Text(
                    'Wallet Address',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textOnPrimary.withOpacity(0.7),
                    ),
                  ),
                  const Icon(
                    Icons.content_copy,
                    size: 16,
                    color: AppColors.textOnPrimary,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Address Value - Uses body (white color)
              Text(
                '${wallet.address.substring(0, 8)}...${wallet.address.substring(wallet.address.length - 8)}',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textOnPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
