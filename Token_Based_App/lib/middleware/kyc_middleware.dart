// ============================================================================
// FILE: middleware/kyc_middleware.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Middleware to check if user has completed KYC verification
/// Usage: Wrap routes that require KYC verification
class KYCMiddleware {
  /// Get KYC status from local storage
  static Future<String?> getKYCStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('kyc_status');
    } catch (e) {
      debugPrint('KYCMiddleware: Error getting KYC status - $e');
      return null;
    }
  }

  /// Check if KYC is verified
  static Future<bool> isKYCVerified() async {
    try {
      final status = await getKYCStatus();
      return status == 'verified';
    } catch (e) {
      debugPrint('KYCMiddleware: Error checking KYC verification - $e');
      return false;
    }
  }

  /// Check if KYC is pending
  static Future<bool> isKYCPending() async {
    try {
      final status = await getKYCStatus();
      return status == 'pending';
    } catch (e) {
      debugPrint('KYCMiddleware: Error checking KYC pending status - $e');
      return false;
    }
  }

  /// Check if KYC is rejected
  static Future<bool> isKYCRejected() async {
    try {
      final status = await getKYCStatus();
      return status == 'rejected';
    } catch (e) {
      debugPrint('KYCMiddleware: Error checking KYC rejection status - $e');
      return false;
    }
  }

  /// Save KYC status
  static Future<void> saveKYCStatus(String status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('kyc_status', status);
      await prefs.setInt(
        'kyc_updated_at',
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      debugPrint('KYCMiddleware: Error saving KYC status - $e');
      rethrow;
    }
  }

  /// Clear KYC status
  static Future<void> clearKYCStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('kyc_status');
      await prefs.remove('kyc_updated_at');
    } catch (e) {
      debugPrint('KYCMiddleware: Error clearing KYC status - $e');
      rethrow;
    }
  }

  /// Check KYC and redirect if needed
  /// Returns true if verified, false otherwise
  static Future<bool> checkAndRedirect(
    BuildContext context, {
    String kycRoute = '/kyc',
    String kycPendingRoute = '/kyc-pending',
    bool allowPending = false,
  }) async {
    final status = await getKYCStatus();

    if (status == 'verified') {
      return true;
    }

    if (status == 'pending' && allowPending) {
      return true;
    }

    if (context.mounted) {
      if (status == 'pending') {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(kycPendingRoute, (route) => false);
      } else {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(kycRoute, (route) => false);
      }
    }

    return false;
  }

  /// Require KYC verification - throws if not verified
  static Future<void> requireKYCVerification(
    BuildContext context, {
    String kycRoute = '/kyc',
    String kycPendingRoute = '/kyc-pending',
  }) async {
    final status = await getKYCStatus();

    if (status != 'verified') {
      if (context.mounted) {
        final route = status == 'pending' ? kycPendingRoute : kycRoute;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              status == 'pending'
                  ? 'Your KYC verification is pending'
                  : 'Please complete KYC verification to continue',
            ),
            backgroundColor: Colors.orange,
          ),
        );

        Navigator.of(context).pushNamedAndRemoveUntil(route, (route) => false);
      }
      throw Exception('KYC verification required');
    }
  }

  /// Get KYC status with detailed info
  static Future<Map<String, dynamic>> getKYCInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final status = prefs.getString('kyc_status');
      final updatedAt = prefs.getInt('kyc_updated_at');

      return {
        'status': status,
        'isVerified': status == 'verified',
        'isPending': status == 'pending',
        'isRejected': status == 'rejected',
        'updatedAt': updatedAt != null
            ? DateTime.fromMillisecondsSinceEpoch(updatedAt)
            : null,
      };
    } catch (e) {
      debugPrint('KYCMiddleware: Error getting KYC info - $e');
      return {
        'status': null,
        'isVerified': false,
        'isPending': false,
        'isRejected': false,
        'updatedAt': null,
      };
    }
  }

  /// Show KYC status message
  static void showKYCStatusMessage(BuildContext context) async {
    final status = await getKYCStatus();

    if (!context.mounted) return;

    String message;
    Color backgroundColor;

    switch (status) {
      case 'verified':
        message = '✓ Your KYC is verified';
        backgroundColor = Colors.green;
        break;
      case 'pending':
        message = '⏳ Your KYC verification is pending';
        backgroundColor = Colors.orange;
        break;
      case 'rejected':
        message = '✗ Your KYC was rejected. Please resubmit.';
        backgroundColor = Colors.red;
        break;
      default:
        message = 'Please complete your KYC verification';
        backgroundColor = Colors.blue;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Check if user can perform action (requires verified KYC)
  static Future<bool> canPerformAction(String action) async {
    // Actions that require KYC verification
    const kycRequiredActions = [
      'tokenize_asset',
      'trade_tokens',
      'withdraw_funds',
      'transfer_tokens',
      'list_asset',
    ];

    if (kycRequiredActions.contains(action)) {
      return await isKYCVerified();
    }

    return true;
  }

  /// Get KYC status color
  static Color getKYCStatusColor(String? status) {
    switch (status) {
      case 'verified':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Get KYC status icon
  static IconData getKYCStatusIcon(String? status) {
    switch (status) {
      case 'verified':
        return Icons.verified_user;
      case 'pending':
        return Icons.hourglass_empty;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  /// Get KYC status display text
  static String getKYCStatusText(String? status) {
    switch (status) {
      case 'verified':
        return 'Verified';
      case 'pending':
        return 'Pending';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Not Submitted';
    }
  }
}
