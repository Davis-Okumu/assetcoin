class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email cannot be empty';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(value) ? null : 'Enter a valid email';
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number cannot be empty';
    final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');
    return phoneRegex.hasMatch(value) ? null : 'Enter a valid phone number';
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password cannot be empty';
    return value.length >= 6 ? null : 'Password must be at least 6 characters';
  }

  static String? validateNotEmpty(String? value, String field) {
    if (value == null || value.isEmpty) return '$field cannot be empty';
    return null;
  }
}
