// ============================================================================
// FILE: middleware/auth_middleware.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Middleware to check if user is authenticated
/// Usage: Wrap routes that require authentication
class AuthMiddleware {
  /// Check if user is logged in
  static Future<bool> isAuthenticated() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final userId = prefs.getInt('user_id');

      return token != null && token.isNotEmpty && userId != null;
    } catch (e) {
      debugPrint('AuthMiddleware: Error checking authentication - $e');
      return false;
    }
  }

  /// Get current user ID
  static Future<int?> getCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt('user_id');
    } catch (e) {
      debugPrint('AuthMiddleware: Error getting user ID - $e');
      return null;
    }
  }

  /// Get auth token
  static Future<String?> getAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    } catch (e) {
      debugPrint('AuthMiddleware: Error getting auth token - $e');
      return null;
    }
  }

  /// Get user role
  static Future<String?> getUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('user_role');
    } catch (e) {
      debugPrint('AuthMiddleware: Error getting user role - $e');
      return null;
    }
  }

  /// Check if user is admin
  static Future<bool> isAdmin() async {
    try {
      final role = await getUserRole();
      return role == 'admin';
    } catch (e) {
      debugPrint('AuthMiddleware: Error checking admin status - $e');
      return false;
    }
  }

  /// Save authentication data
  static Future<void> saveAuthData({
    required String token,
    required int userId,
    required String role,
    String? email,
    String? phone,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setInt('user_id', userId);
      await prefs.setString('user_role', role);
      if (email != null) await prefs.setString('user_email', email);
      if (phone != null) await prefs.setString('user_phone', phone);
      await prefs.setInt(
        'login_timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      debugPrint('AuthMiddleware: Error saving auth data - $e');
      rethrow;
    }
  }

  /// Clear authentication data (logout)
  static Future<void> clearAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_id');
      await prefs.remove('user_role');
      await prefs.remove('user_email');
      await prefs.remove('user_phone');
      await prefs.remove('login_timestamp');
      await prefs.remove('kyc_status');
    } catch (e) {
      debugPrint('AuthMiddleware: Error clearing auth data - $e');
      rethrow;
    }
  }

  /// Check authentication and redirect if needed
  /// Returns true if authenticated, false otherwise
  static Future<bool> checkAndRedirect(
    BuildContext context, {
    String loginRoute = '/login',
  }) async {
    final isAuth = await isAuthenticated();

    if (!isAuth && context.mounted) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(loginRoute, (route) => false);
    }

    return isAuth;
  }

  /// Require authentication - throws if not authenticated
  static Future<void> requireAuth(
    BuildContext context, {
    String loginRoute = '/login',
  }) async {
    final isAuth = await isAuthenticated();

    if (!isAuth) {
      if (context.mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(loginRoute, (route) => false);
      }
      throw Exception('Authentication required');
    }
  }

  /// Require admin role - throws if not admin
  static Future<void> requireAdmin(
    BuildContext context, {
    String unauthorizedRoute = '/home',
  }) async {
    await requireAuth(context);

    final isAdminUser = await isAdmin();

    if (!isAdminUser) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Access denied: Admin privileges required'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(unauthorizedRoute, (route) => false);
      }
      throw Exception('Admin privileges required');
    }
  }

  /// Get user info from storage
  static Future<Map<String, dynamic>> getUserInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {
        'userId': prefs.getInt('user_id'),
        'role': prefs.getString('user_role'),
        'email': prefs.getString('user_email'),
        'phone': prefs.getString('user_phone'),
        'token': prefs.getString('auth_token'),
        'loginTimestamp': prefs.getInt('login_timestamp'),
      };
    } catch (e) {
      debugPrint('AuthMiddleware: Error getting user info - $e');
      return {};
    }
  }

  /// Check if session is expired (optional - implement if using time-based tokens)
  static Future<bool> isSessionExpired({int expiryHours = 24}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginTimestamp = prefs.getInt('login_timestamp');

      if (loginTimestamp == null) return true;

      final loginTime = DateTime.fromMillisecondsSinceEpoch(loginTimestamp);
      final expiryTime = loginTime.add(Duration(hours: expiryHours));

      return DateTime.now().isAfter(expiryTime);
    } catch (e) {
      debugPrint('AuthMiddleware: Error checking session expiry - $e');
      return true;
    }
  }
}
