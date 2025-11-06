// ============================================
// FILE: controllers/auth_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../services/biometrics_service.dart';
import '../services/analytics_service.dart';
import '../services/cache_service.dart';
import '../services/transaction_service.dart';
import '../repositories/transaction_repository.dart';
import '../config/env.dart';

class AuthController extends GetxController {
  // Observable variables
  final isLoading = false.obs;
  final isLoggedIn = false.obs;
  final currentUser = Rxn<Map<String, dynamic>>();
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;
  final rememberMe = false.obs;
  final biometricEnabled = false.obs;

  // Transaction observables
  final pendingTransactions = <Map<String, dynamic>>[].obs;
  final transactions = <Map<String, dynamic>>[].obs;
  final filteredTransactions = <Map<String, dynamic>>[].obs;
  final filterType = 'all'.obs;

  // Text controllers
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final nationalIdController = TextEditingController();
  final otpController = TextEditingController();

  // TransactionService instance
  late final TransactionService transactionService;

  @override
  void onInit() {
    super.onInit();

    _initializeTransactionService(); // async initialization

    checkLoginStatus();
    checkBiometricStatus();
  }

  /// Initialize TransactionService after fetching cached token
  Future<void> _initializeTransactionService() async {
    final cachedToken = await AuthService.getToken();

    transactionService = TransactionService(
      transactionRepository: TransactionRepository(
        baseUrl: Environment.baseUrl,
        getAuthToken: () => cachedToken ?? '',
      ),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    nationalIdController.dispose();
    otpController.dispose();
    super.onClose();
  }

  // Check if user is logged in
  Future<void> checkLoginStatus() async {
    try {
      final loggedIn = await AuthService.isLoggedIn();
      isLoggedIn.value = loggedIn;

      if (loggedIn) {
        final user = await AuthService.getUser();
        currentUser.value = user;
      }
    } catch (e) {
      debugPrint('Error checking login status: $e');
    }
  }

  // Check biometric status
  Future<void> checkBiometricStatus() async {
    try {
      biometricEnabled.value = await BiometricService.isBiometricLoginEnabled();
    } catch (e) {
      debugPrint('Error checking biometric status: $e');
    }
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  // Login
  Future<bool> login() async {
    try {
      isLoading.value = true;

      final identifier = emailController.text.trim();
      final password = passwordController.text.trim();

      if (identifier.isEmpty || password.isEmpty) {
        Get.snackbar(
          'Error',
          'Please enter email/phone and password',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      final response = await AuthService.login(
        identifier: identifier,
        password: password,
      );

      currentUser.value = response['user'];
      isLoggedIn.value = true;

      await CacheService.cacheUserData(response['user']);
      await AnalyticsService.logLogin('email');

      Get.snackbar(
        'Success',
        'Welcome back!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Login Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Login with biometric
  Future<bool> loginWithBiometric() async {
    try {
      isLoading.value = true;

      final authenticated = await BiometricService.authenticateForLogin();
      if (!authenticated) return false;

      final cachedUser = await CacheService.getCachedUserData();
      if (cachedUser != null) {
        currentUser.value = cachedUser;
        isLoggedIn.value = true;
        await AnalyticsService.logLogin('biometric');
        return true;
      }

      return false;
    } catch (e) {
      Get.snackbar(
        'Biometric Login Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Register
  Future<bool> register() async {
    try {
      isLoading.value = true;

      final firstName = firstNameController.text.trim();
      final lastName = lastNameController.text.trim();
      final phone = phoneController.text.trim();
      final email = emailController.text.trim();
      final nationalId = nationalIdController.text.trim();
      final password = passwordController.text.trim();
      final confirmPassword = confirmPasswordController.text.trim();

      if (firstName.isEmpty ||
          lastName.isEmpty ||
          phone.isEmpty ||
          email.isEmpty ||
          nationalId.isEmpty ||
          password.isEmpty) {
        Get.snackbar(
          'Error',
          'Please fill all fields',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      if (password != confirmPassword) {
        Get.snackbar(
          'Error',
          'Passwords do not match',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      await AuthService.register(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        email: email,
        nationalId: nationalId,
        password: password,
      );

      await AnalyticsService.logSignUp('email');

      Get.snackbar(
        'Success',
        'Account created successfully! Please verify your phone.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Registration Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Send OTP
  Future<bool> sendOTP(String identifier) async {
    try {
      isLoading.value = true;
      await AuthService.sendOTP(identifier);

      Get.snackbar(
        'Success',
        'OTP sent to $identifier',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send OTP: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ========================
  // NEW OTP METHODS
  // ========================

  /// Verify OTP for signup or password reset
  Future<bool> verifyOtp(String identifier, String otp) async {
    try {
      isLoading.value = true;

      final success = await AuthService.verifyOTP(identifier, otp);

      if (success) {
        Get.snackbar(
          'Success',
          'OTP verified successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      } else {
        Get.snackbar(
          'Error',
          'Invalid OTP. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'OTP verification failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Resend OTP
  Future<void> resendOtp(String identifier) async {
    try {
      isLoading.value = true;

      await AuthService.sendOTP(identifier);

      Get.snackbar(
        'Success',
        'OTP has been resent to $identifier',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to resend OTP: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get transaction receipt
  Future<Map<String, dynamic>?> getTransactionReceipt(int transactionId) async {
    try {
      return await transactionService.getTransactionReceipt(transactionId);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to get receipt: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return null;
    }
  }

  // Get pending transactions
  Future<void> fetchPendingTransactions() async {
    try {
      isLoading.value = true;
      final pending = await transactionService.getPendingTransactions();
      pendingTransactions.value = pending;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch pending transactions: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Filter transactions
  void filterTransactions(String type) {
    filterType.value = type;

    if (type == 'all') {
      filteredTransactions.value = transactions.toList();
    } else if (type == 'sent') {
      filteredTransactions.value = transactions
          .where((tx) => tx['fromUserId'] != null)
          .toList();
    } else if (type == 'received') {
      filteredTransactions.value = transactions
          .where((tx) => tx['fromUserId'] == null)
          .toList();
    }
  }

  // Get total sent amount
  double get totalSentAmount {
    return transactions
        .where((tx) => tx['fromUserId'] != null)
        .fold(0.0, (sum, tx) => sum + (tx['amount'] ?? 0.0));
  }

  // Get total received amount
  double get totalReceivedAmount {
    return transactions
        .where((tx) => tx['fromUserId'] == null)
        .fold(0.0, (sum, tx) => sum + (tx['amount'] ?? 0.0));
  }

  // Get transaction count
  int get transactionCount => transactions.length;
}
