import 'package:flutter/material.dart';
import '../../themes/colors.dart';
import '../../themes/text_styles.dart';

// Placeholder model for Token data structure
class Token {
  final String name;
  final String symbol;
  final double supply;
  final double priceUsd;

  Token({
    required this.name,
    required this.symbol,
    required this.supply,
    required this.priceUsd,
  });
}

class TokenCard extends StatelessWidget {
  final Token token;
  final VoidCallback? onTap;

  const TokenCard({super.key, required this.token, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: AppColors.secondary.withAlpha(50),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Token Name and Symbol - Uses heading
              Text(
                '${token.name} (${token.symbol})',
                style: AppTextStyles.heading.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(height: 8),

              // Price Label - Uses caption
              Text('Price (USD)', style: AppTextStyles.caption),
              // Price Value - Uses subHeading
              Text(
                '\$${token.priceUsd.toStringAsFixed(2)}',
                style: AppTextStyles.subHeading.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Supply Label - Uses caption
              Text('Total Supply', style: AppTextStyles.caption),
              // Supply Value - Uses bodyBold
              Text(
                token.supply.toStringAsFixed(0),
                style: AppTextStyles.bodyBold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
