import 'package:flutter/material.dart';
import '../../themes/colors.dart';
import '../../themes/text_styles.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final double? width;
  final bool outline;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.width,
    this.outline = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      child: outline
          ? OutlinedButton(
              onPressed: enabled ? onPressed : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: enabled ? AppColors.primary : Colors.grey,
                side: BorderSide(
                  color: enabled ? AppColors.primary : Colors.grey,
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                label,
                style: AppTextStyles.buttonText.copyWith(
                  color: enabled ? AppColors.primary : Colors.black38,
                ),
              ),
            )
          : ElevatedButton(
              onPressed: enabled ? onPressed : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: enabled ? AppColors.primary : Colors.grey,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                label,
                style: AppTextStyles.buttonText.copyWith(
                  color: enabled ? Colors.white : Colors.black38,
                ),
              ),
            ),
    );
  }
}
