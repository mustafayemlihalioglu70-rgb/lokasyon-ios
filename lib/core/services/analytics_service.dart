import 'package:firebase_analytics/firebase_analytics.dart';
import 'logger_service.dart';

class AnalyticsService {
  AnalyticsService._();

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  static Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
      LoggerService.d('Logged event: $name with params: $parameters');
    } catch (e, stack) {
      LoggerService.e('Failed to log event: $name', e, stack);
    }
  }

  static Future<void> logAppOpen() async {
    await logEvent('app_open');
  }

  static Future<void> setCurrentUser(String? uid) async {
    try {
      await _analytics.setUserId(id: uid);
      LoggerService.d('User ID set in Analytics: $uid');
    } catch (e, stack) {
      LoggerService.e('Failed to set user ID in Analytics', e, stack);
    }
  }
}
