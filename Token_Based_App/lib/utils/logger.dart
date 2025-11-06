import 'dart:developer' as developer;

/// Simple app-wide logging utility
class Logger {
  /// Initialize the logger (optional, for main.dart)
  static void init() {
    info('Logger initialized');
  }

  /// Log an informational message
  static void info(String message) {
    developer.log(message, name: 'INFO', time: DateTime.now());
  }

  /// Log an error with optional stacktrace or error object
  static void error(String message, [dynamic error]) {
    developer.log(message, name: 'ERROR', error: error, time: DateTime.now());
  }

  /// Log a warning message
  static void warning(String message) {
    developer.log(message, name: 'WARNING', time: DateTime.now());
  }
}
