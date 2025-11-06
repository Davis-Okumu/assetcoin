// ============================================================================
// FILE: views/layout/main_layout.dart
// ============================================================================

import 'package:flutter/material.dart';

// Views
import 'package:asset_coin/views/home/dashboard_page.dart';
import 'package:asset_coin/views/wallet/wallet_page.dart';
import 'package:asset_coin/views/assets/assets_page.dart';
import 'package:asset_coin/views/trading/trading_page.dart';
import 'package:asset_coin/views/profile/profile_page.dart';

// Widgets
import 'package:asset_coin/views/layout/navigation_bar.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DashboardPage(),
    WalletPage(),
    AssetsPage(),
    TradingPage(),
    ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
