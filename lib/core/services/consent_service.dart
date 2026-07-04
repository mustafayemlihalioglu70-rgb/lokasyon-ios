import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'logger_service.dart';

part 'consent_service.g.dart';

class ConsentState {
  final bool hasDecided;
  final bool analyticsConsent;
  final bool crashlyticsConsent;
  final String consentVersion;
  final DateTime? acceptedAt;
  final String appVersion;

  const ConsentState({
    required this.hasDecided,
    required this.analyticsConsent,
    required this.crashlyticsConsent,
    required this.consentVersion,
    this.acceptedAt,
    required this.appVersion,
  });

  factory ConsentState.initial() => const ConsentState(
        hasDecided: false,
        analyticsConsent: false,
        crashlyticsConsent: false,
        consentVersion: '1.0',
        acceptedAt: null,
        appVersion: '',
      );

  Map<String, dynamic> toJson() => {
        'hasDecided': hasDecided,
        'analyticsConsent': analyticsConsent,
        'crashlyticsConsent': crashlyticsConsent,
        'consentVersion': consentVersion,
        'acceptedAt': acceptedAt?.toIso8601String(),
        'appVersion': appVersion,
      };

  factory ConsentState.fromJson(Map<String, dynamic> json) => ConsentState(
        hasDecided: (json['hasDecided'] as bool?) ?? false,
        analyticsConsent: (json['analyticsConsent'] as bool?) ?? false,
        crashlyticsConsent: (json['crashlyticsConsent'] as bool?) ?? false,
        consentVersion: (json['consentVersion'] as String?) ?? '1.0',
        acceptedAt: json['acceptedAt'] != null ? DateTime.tryParse(json['acceptedAt'] as String) : null,
        appVersion: (json['appVersion'] as String?) ?? '',
      );

  ConsentState copyWith({
    bool? hasDecided,
    bool? analyticsConsent,
    bool? crashlyticsConsent,
    String? consentVersion,
    DateTime? acceptedAt,
    String? appVersion,
  }) {
    return ConsentState(
      hasDecided: hasDecided ?? this.hasDecided,
      analyticsConsent: analyticsConsent ?? this.analyticsConsent,
      crashlyticsConsent: crashlyticsConsent ?? this.crashlyticsConsent,
      consentVersion: consentVersion ?? this.consentVersion,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      appVersion: appVersion ?? this.appVersion,
    );
  }
}

@riverpod
class ConsentNotifier extends _$ConsentNotifier {
  static const _storageKey = 'gdpr_consent_state';
  final _storage = const FlutterSecureStorage();

  @override
  FutureOr<ConsentState> build() async {
    // Start with disabled by default
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    } catch (_) {}

    final saved = await _storage.read(key: _storageKey);
    if (saved != null) {
      try {
        final consent = ConsentState.fromJson(jsonDecode(saved) as Map<String, dynamic>);
        await _applyConsent(consent);
        return consent;
      } catch (e, stack) {
        LoggerService.e('Failed to parse saved GDPR consent preferences', e, stack);
      }
    }
    return ConsentState.initial();
  }

  Future<void> saveConsent({required bool analytics, required bool crashlytics}) async {
    final packageInfo = await PackageInfo.fromPlatform();
    final newState = ConsentState(
      hasDecided: true,
      analyticsConsent: analytics,
      crashlyticsConsent: crashlytics,
      consentVersion: '1.0',
      acceptedAt: DateTime.now(),
      appVersion: packageInfo.version,
    );

    state = AsyncValue.data(newState);
    await _storage.write(key: _storageKey, value: jsonEncode(newState.toJson()));
    await _applyConsent(newState);
  }

  Future<void> _applyConsent(ConsentState consent) async {
    try {
      LoggerService.i('Applying telemetry consent settings: Analytics=${consent.analyticsConsent}, Crashlytics=${consent.crashlyticsConsent}');
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(consent.analyticsConsent);
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(consent.crashlyticsConsent);
    } catch (e, stack) {
      LoggerService.e('Failed to apply tracking preferences to Firebase', e, stack);
    }
  }
}
