// ============================================
// FILE: exceptions/validation_exceptions.dart
// =======================================
class ValidationException implements Exception {
  final String field;
  final String message;

  ValidationException({required this.field, required this.message});

  @override
  String toString() => "ValidationException on '$field': $message";
}
