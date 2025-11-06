// ============================================================================
// FILE: views/welcome/welcome_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Config
import 'package:asset_coin/config/routes.dart';
import 'package:asset_coin/config/constants.dart';

// Widgets
import 'package:asset_coin/widgets/buttons/custom_button.dart';

// Themes
import 'package:asset_coin/themes/colors.dart';
import 'package:asset_coin/themes/text_styles.dart';
import 'package:asset_coin/themes/dimensions.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentPage = ValueNotifier<int>(0);
  final int _totalPages = 4;

  // Onboarding content data
  final List<Map<String, String>> _onboardingSlides = [
    {
      'image': 'assets/images/welcome_1.png',
      'title': 'Tokenize Your Assets',
      'description':
          'Transform your real-world assets into tradable digital tokens with secure blockchain-like technology',
    },
    {
      'image': 'assets/images/welcome_2.png',
      'title': 'Trade Securely',
      'description':
          'Buy and sell tokenized assets with enterprise-grade security and transparent ownership tracking',
    },
    {
      'image': 'assets/images/welcome_3.png',
      'title': 'Monitor Investments',
      'description':
          'Track your portfolio performance in real-time with comprehensive analytics and market insights',
    },
    {
      'image': 'assets/images/welcome_4.png',
      'title': 'Ready to Start?',
      'description':
          'Join thousands of users managing their assets digitally and unlock new investment opportunities',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageChanged);
  }

  void _onPageChanged() {
    _currentPage.value = _pageController.page?.round() ?? 0;
  }

  void _navigateToLogin() {
    Get.offAllNamed(AppRoutes.login);
  }

  void _skipOnboarding() {
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    _currentPage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button (Top Right)
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                child: TextButton(
                  onPressed: _skipOnboarding,
                  child: Text(
                    'Skip',
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            // PageView for onboarding slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _totalPages,
                itemBuilder: (context, index) {
                  return _OnboardingSlide(
                    image: _onboardingSlides[index]['image']!,
                    title: _onboardingSlides[index]['title']!,
                    description: _onboardingSlides[index]['description']!,
                  );
                },
              ),
            ),

            // Bottom Section with Dots and Button
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              child: Column(
                children: [
                  // Progress Dots
                  ValueListenableBuilder<int>(
                    valueListenable: _currentPage,
                    builder: (context, currentPage, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_totalPages, (index) {
                          return GestureDetector(
                            onTap: () => _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            ),
                            child: Container(
                              width: currentPage == index ? 24 : 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: currentPage == index
                                    ? AppColors.primary
                                    : AppColors.border,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),

                  const SizedBox(height: AppDimensions.paddingLarge),

                  // Get Started Button
                  ValueListenableBuilder<int>(
                    valueListenable: _currentPage,
                    builder: (context, currentPage, child) {
                      final isLastPage = currentPage == _totalPages - 1;
                      return AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: isLastPage ? 1.0 : 0.0,
                        child: Visibility(
                          visible: isLastPage,
                          child: CustomButton(
                            label: 'Get Started',
                            onPressed: _navigateToLogin,
                            enabled: isLastPage,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  final String image;
  final String title;
  final String description;

  const _OnboardingSlide({
    required this.image,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image
          Container(
            height: 250,
            margin: const EdgeInsets.only(bottom: AppDimensions.paddingLarge),
            child: Image.asset(
              image,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.account_balance_wallet,
                    size: 80,
                    color: AppColors.primary,
                  ),
                );
              },
            ),
          ),

          // Title
          Text(
            title,
            style: AppTextStyles.headline2.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppDimensions.paddingMedium),

          // Description
          Text(
            description,
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
