import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class LoggerService {
  LoggerService._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: kReleaseMode ? 0 : 2,
      errorMethodCount: kReleaseMode ? 0 : 8,
      lineLength: 120,
      colors: !kReleaseMode,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
    filter: ProductionFilter(),
  );

  static void d(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _logger.d(message, error: error, stackTrace: stackTrace);
    }
  }

  static void i(String message, [dynamic error, StackTrace? stackTrace]) {
    if (!kReleaseMode) {
      _logger.i(message, error: error, stackTrace: stackTrace);
    } else {
      // In production/release, print structured log statement if required
      debugPrint('[INFO] ${DateTime.now().toIso8601String()}: $message');
    }
  }

  static void w(String message, [dynamic error, StackTrace? stackTrace]) {
    if (!kReleaseMode) {
      _logger.w(message, error: error, stackTrace: stackTrace);
    } else {
      debugPrint('[WARN] ${DateTime.now().toIso8601String()}: $message');
    }
    
    try {
      FirebaseCrashlytics.instance.log('[WARN] $message');
      if (error != null) {
        FirebaseCrashlytics.instance.recordError(error, stackTrace, reason: message, fatal: false);
      }
    } catch (_) {}
  }

  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    if (!kReleaseMode) {
      _logger.e(message, error: error, stackTrace: stackTrace);
    } else {
      debugPrint('[ERROR] ${DateTime.now().toIso8601String()}: $message');
    }

    try {
      FirebaseCrashlytics.instance.log('[ERROR] $message');
      FirebaseCrashlytics.instance.recordError(error ?? message, stackTrace, reason: message, fatal: false);
    } catch (_) {}
  }

  static void setCustomKey(String key, Object value) {
    try {
      FirebaseCrashlytics.instance.setCustomKey(key, value);
    } catch (_) {}
  }
}
