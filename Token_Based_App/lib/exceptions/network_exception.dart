// ============================================
// FILE: exceptions/network_exceptions.dart
// =======================================
class NetworkException implements Exception {
  final String message;

  NetworkException([
    this.message = "Network error, please check your connection",
  ]);

  @override
  String toString() => "NetworkException: $message";
}
