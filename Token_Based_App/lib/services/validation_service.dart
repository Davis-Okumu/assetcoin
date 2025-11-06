// ============================================
// FILE: services/validation_service.dart
// ============================================

class ValidationService {
  // Validate email
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  // Validate phone number (Kenyan format)
  static bool isValidPhone(String phone) {
    // Remove spaces and special characters
    final cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    // Check Kenyan phone formats
    final phoneRegex = RegExp(r'^(\+254|254|0)?[17]\d{8}$');
    return phoneRegex.hasMatch(cleaned);
  }

  // Format phone number to international format
  static String formatPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    if (cleaned.startsWith('+254')) {
      return cleaned;
    } else if (cleaned.startsWith('254')) {
      return '+$cleaned';
    } else if (cleaned.startsWith('0')) {
      return '+254${cleaned.substring(1)}';
    }
    return '+254$cleaned';
  }

  // Validate password strength
  static Map<String, dynamic> validatePassword(String password) {
    final hasMinLength = password.length >= 8;
    final hasUpperCase = password.contains(RegExp(r'[A-Z]'));
    final hasLowerCase = password.contains(RegExp(r'[a-z]'));
    final hasDigit = password.contains(RegExp(r'[0-9]'));
    final hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    final isValid = hasMinLength && hasUpperCase && hasLowerCase && hasDigit;

    return {
      'isValid': isValid,
      'hasMinLength': hasMinLength,
      'hasUpperCase': hasUpperCase,
      'hasLowerCase': hasLowerCase,
      'hasDigit': hasDigit,
      'hasSpecialChar': hasSpecialChar,
      'strength': _calculatePasswordStrength(
        hasMinLength,
        hasUpperCase,
        hasLowerCase,
        hasDigit,
        hasSpecialChar,
      ),
    };
  }

  static String _calculatePasswordStrength(
    bool hasMinLength,
    bool hasUpperCase,
    bool hasLowerCase,
    bool hasDigit,
    bool hasSpecialChar,
  ) {
    int score = 0;
    if (hasMinLength) score++;
    if (hasUpperCase) score++;
    if (hasLowerCase) score++;
    if (hasDigit) score++;
    if (hasSpecialChar) score++;

    if (score <= 2) return 'Weak';
    if (score <= 3) return 'Medium';
    if (score <= 4) return 'Strong';
    return 'Very Strong';
  }

  // Validate national ID (Kenyan format)
  static bool isValidNationalId(String nationalId) {
    final cleaned = nationalId.replaceAll(RegExp(r'\s'), '');
    return cleaned.length >= 7 &&
        cleaned.length <= 8 &&
        RegExp(r'^\d+$').hasMatch(cleaned);
  }

  // Validate amount
  static bool isValidAmount(String amount) {
    if (amount.isEmpty) return false;
    final value = double.tryParse(amount);
    return value != null && value > 0;
  }

  // Validate required field
  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  // Validate minimum length
  static bool hasMinLength(String value, int minLength) {
    return value.length >= minLength;
  }

  // Validate maximum length
  static bool hasMaxLength(String value, int maxLength) {
    return value.length <= maxLength;
  }

  // Validate alphanumeric
  static bool isAlphanumeric(String value) {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value);
  }

  // Validate alphabetic only
  static bool isAlphabetic(String value) {
    return RegExp(r'^[a-zA-Z\s]+$').hasMatch(value);
  }

  // Validate numeric only
  static bool isNumeric(String value) {
    return RegExp(r'^[0-9]+$').hasMatch(value);
  }

  // Validate URL
  static bool isValidUrl(String url) {
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );
    return urlRegex.hasMatch(url);
  }

  // Validate date format (YYYY-MM-DD)
  static bool isValidDate(String date) {
    try {
      DateTime.parse(date);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Validate age (must be 18+)
  static bool isValidAge(String dateOfBirth) {
    try {
      final dob = DateTime.parse(dateOfBirth);
      final today = DateTime.now();
      var age = today.year - dob.year;

      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }

      return age >= 18;
    } catch (e) {
      return false;
    }
  }
}
