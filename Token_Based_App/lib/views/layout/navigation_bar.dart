// ============================================================================
// FILE: views/layout/navigation_bar.dart
// ============================================================================

import 'package:flutter/material.dart';

// Widgets
import 'package:asset_coin/widgets/layout/bottom_nav_bar.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';

class AppNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavBar(
        currentIndex: currentIndex,
        onTap: onTap,
        items: const [
          BottomNavBarItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Home',
          ),
          BottomNavBarItem(
            icon: Icons.account_balance_wallet_outlined,
            activeIcon: Icons.account_balance_wallet,
            label: 'Wallet',
          ),
          BottomNavBarItem(
            icon: Icons.pie_chart_outline,
            activeIcon: Icons.pie_chart,
            label: 'Assets',
          ),
          BottomNavBarItem(
            icon: Icons.trending_up_outlined,
            activeIcon: Icons.trending_up,
            label: 'Trading',
          ),
          BottomNavBarItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
