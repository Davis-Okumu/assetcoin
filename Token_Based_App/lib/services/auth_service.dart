// ============================================
// FILE: services/auth_service.dart
// ============================================

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // Cached token for synchronous access
  static String? cachedToken;

  // Register new user
  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    required String nationalId,
    required String password,
  }) async {
    final response = await ApiService.post('/auth/register', {
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'nationalId': nationalId,
      'password': password,
    }, requiresAuth: false);

    return response;
  }

  // Login user
  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final response = await ApiService.post('/auth/login', {
      'identifier': identifier,
      'password': password,
    }, requiresAuth: false);

    final token = response['token'] as String?;
    if (token != null) await saveToken(token);
    await saveUser(response['user']);

    return response;
  }

  // Logout
  static Future<void> logout() async {
    cachedToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // Save token
  static Future<void> saveToken(String token) async {
    cachedToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Get token (async)
  static Future<String?> getToken() async {
    if (cachedToken != null) return cachedToken;
    final prefs = await SharedPreferences.getInstance();
    cachedToken = prefs.getString(_tokenKey);
    return cachedToken;
  }

  // Load cached token on app start
  static Future<void> loadCachedToken() async {
    final prefs = await SharedPreferences.getInstance();
    cachedToken = prefs.getString(_tokenKey);
  }

  // Save user data
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  // Get user data
  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Request password reset
  static Future<void> requestPasswordReset(String email) async {
    await ApiService.post('/auth/forgot-password', {
      'email': email,
    }, requiresAuth: false);
  }

  // Reset password with OTP
  static Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    await ApiService.post('/auth/reset-password', {
      'email': email,
      'otp': otp,
      'newPassword': newPassword,
    }, requiresAuth: false);
  }

  // Change password
  static Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await ApiService.put('/auth/change-password', {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
  }

  // ====================
  // NEW OTP METHODS
  // ====================

  /// Verify OTP for signup or password reset
  /// Accepts either phone or email as identifier
  static Future<bool> verifyOTP(String identifier, String otp) async {
    final response = await ApiService.post('/auth/verify-otp', {
      'identifier': identifier,
      'otp': otp,
    }, requiresAuth: false);

    return response['verified'] ?? false;
  }

  /// Send OTP to phone or email
  static Future<void> sendOTP(String identifier) async {
    await ApiService.post('/auth/send-otp', {
      'identifier': identifier,
    }, requiresAuth: false);
  }

  // ====================
  // User profile methods
  // ====================

  // Get user profile
  static Future<Map<String, dynamic>> getProfile() async {
    final response = await ApiService.get('/auth/profile');
    await saveUser(response['user']);
    return response['user'];
  }

  // Update profile
  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> updates,
  ) async {
    final response = await ApiService.put('/auth/profile', updates);
    await saveUser(response['user']);
    return response['user'];
  }

  // Delete account
  static Future<void> deleteAccount() async {
    await ApiService.delete('/auth/account');
    await logout();
  }
}
