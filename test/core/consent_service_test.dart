import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/core/services/consent_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ConsentState serialization and default status checks', () {
    final initial = ConsentState.initial();
    
    expect(initial.hasDecided, isFalse);
    expect(initial.analyticsConsent, isFalse);
    expect(initial.crashlyticsConsent, isFalse);
    expect(initial.consentVersion, equals('1.0'));
    expect(initial.acceptedAt, isNull);

    final json = initial.toJson();
    expect(json['hasDecided'], isFalse);
    expect(json['analyticsConsent'], isFalse);

    final parsed = ConsentState.fromJson(json);
    expect(parsed.hasDecided, isFalse);
    expect(parsed.analyticsConsent, isFalse);
  });

  test('ConsentState copyWith updates values correctly', () {
    final initial = ConsentState.initial();
    final updated = initial.copyWith(
      analyticsConsent: true,
      crashlyticsConsent: true,
      hasDecided: true,
      acceptedAt: DateTime(2026, 6, 27),
    );

    expect(updated.analyticsConsent, isTrue);
    expect(updated.crashlyticsConsent, isTrue);
    expect(updated.hasDecided, isTrue);
    expect(updated.acceptedAt, equals(DateTime(2026, 6, 27)));
  });
}
