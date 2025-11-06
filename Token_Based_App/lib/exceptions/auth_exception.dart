// ============================================
// FILE: exceptions/auth_exceptions.dart
// =======================================
class AuthException implements Exception {
  final String message;

  AuthException([this.message = "Authentication failed"]);

  @override
  String toString() => "AuthException: $message";
}
