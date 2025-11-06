// ============================================
// FILE: services/biometric_service.dart
// ============================================

import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricService {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Check if biometric authentication is available on the device
  static Future<bool> isBiometricAvailable() async {
    try {
      return await _auth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  /// Check if the device supports biometric authentication
  static Future<bool> isDeviceSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (e) {
      return false;
    }
  }

  /// Get the list of available biometric types on the device
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// Authenticate the user using biometrics or device credentials
  static Future<bool> authenticate({
    String reason = 'Please authenticate to continue',
    bool biometricOnly = false,
    bool stickyAuth = false,
  }) async {
    try {
      final bool canAuth =
          await isBiometricAvailable() || await isDeviceSupported();

      if (!canAuth) return false;

      // ============================================
      // START: UPDATED CODE FOR local_auth 3.0.0
      // ============================================
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly, // Pass directly
        persistAcrossBackgrounding: stickyAuth, // This was renamed
      );
      // ============================================
      // END: UPDATED CODE
      // ============================================
    } catch (e) {
      // If user cancels or fails, just return false
      // For v3.0.0, you might want to catch (e as LocalAuthException)
      // to handle specific error codes, but returning false is still fine.
      return false;
    }
  }

  /// Enable biometric login
  static Future<void> enableBiometricLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', true);
  }

  /// Disable biometric login
  static Future<void> disableBiometricLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', false);
  }

  /// Check if biometric login is enabled
  static Future<bool> isBiometricLoginEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('biometric_enabled') ?? false;
  }

  /// Authenticate for login
  static Future<bool> authenticateForLogin() async {
    if (!await isBiometricLoginEnabled()) return false;
    return await authenticate(reason: "Authenticate to login");
  }

  /// Authenticate for transactions
  static Future<bool> authenticateForTransaction() async {
    return await authenticate(reason: "Authenticate to authorize payment");
  }

  /// Convert biometric type to a user-friendly string
  static String getBiometricTypeString(List<BiometricType> types) {
    if (types.contains(BiometricType.face)) return "Face ID";
    if (types.contains(BiometricType.fingerprint)) return "Fingerprint";
    if (types.contains(BiometricType.iris)) return "Iris";
    return "Biometric";
  }
}
