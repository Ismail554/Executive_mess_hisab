import 'package:flutter/foundation.dart';

/// Debug-mode structured logger (never emits in release builds).
abstract final class AppLogger {
  static void debug(String message) {
    if (kDebugMode) debugPrint('[MessManager][DEBUG] $message');
  }

  static void info(String message) {
    if (kDebugMode) debugPrint('[MessManager][INFO] $message');
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[MessManager][ERROR] $message');
      if (error != null) debugPrint('  Cause: $error');
      if (stackTrace != null) debugPrint('  Stack: $stackTrace');
    }
  }
}
