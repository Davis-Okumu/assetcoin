// ============================================================================
// FILE: views/home/home_screen.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:asset_coin/config/routes.dart';

// Views
import 'package:asset_coin/views/home/dashboard_page.dart';
import 'package:asset_coin/views/layout/main_layout.dart';

// Controllers
import 'package:asset_coin/controllers/auth_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  void _checkAuthStatus() {
    // If user is authenticated, navigate to main layout
    if (_authController.isLoggedIn.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainLayout()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text('Loading...', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
