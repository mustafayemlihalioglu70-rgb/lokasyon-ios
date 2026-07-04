import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokasyon/main.dart';
import 'package:lokasyon/features/auth/domain/repositories/auth_repository.dart';
import 'package:lokasyon/features/auth/presentation/providers/auth_providers.dart';
import 'package:lokasyon/features/auth/domain/entities/user_profile.dart';
import 'package:lokasyon/features/living_city/domain/entities/weather_data.dart';
import 'package:lokasyon/features/living_city/presentation/providers/living_city_providers.dart';
import 'package:lokasyon/features/discover/presentation/providers/discover_providers.dart';
import 'package:lokasyon/features/discover/presentation/screens/discover_screen.dart';
import 'package:lokasyon/features/discover/domain/entities/discover_marker.dart';
import 'package:lokasyon/core/utils/result.dart';
import 'package:lokasyon/core/errors/failures.dart';

import 'package:visibility_detector/visibility_detector.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Stream<UserProfile?> get authStateChanges => Stream.value(
        UserProfile(
          uid: 'test_user',
          username: 'testuser',
          displayName: 'Test User',
          city: 'Istanbul',
          role: 'user',
          emailVerified: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

  @override
  Future<Result<UserProfile, Failure>> signIn({required String email, required String password}) async {
    return const FailureResult(UnknownFailure());
  }

  @override
  Future<Result<UserProfile, Failure>> signUp({required String email, required String password}) async {
    return const FailureResult(UnknownFailure());
  }

  @override
  Future<Result<void, Failure>> signOut() async {
    return const Success(null);
  }

  @override
  Future<Result<UserProfile, Failure>> signInWithGoogle() async => const FailureResult(UnknownFailure());

  @override
  Future<Result<UserProfile, Failure>> signInWithApple() async => const FailureResult(UnknownFailure());

  @override
  Future<Result<void, Failure>> sendVerificationEmail() async => const Success(null);

  @override
  Future<Result<void, Failure>> reloadUser() async => const Success(null);

  @override
  Future<Result<void, Failure>> completeProfile(UserProfile profile, {String? phoneNumber, bool? phoneVerified}) async => const Success(null);

  @override
  Future<Result<bool, Failure>> isUsernameUnique(String username) async => const Success(true);
}

class MockMarkerNotifier extends MarkerNotifier {
  @override
  FutureOr<List<DiscoverMarker>> build() {
    return [];
  }

  @override
  Future<void> fetchRemoteMarkersForCurrentViewport() async {}
}

void main() {
  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  testWidgets('App loads successfully and displays Discover screen shell', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          weatherProvider.overrideWith((ref) => WeatherData(
                condition: WeatherCondition.sunny,
                temperature: 24.0,
                description: 'Güneşli',
                timestamp: DateTime.now(),
              )),
          cityScoreProvider.overrideWith((ref) => 85),
          markerNotifierProvider.overrideWith(() => MockMarkerNotifier()),
        ],
        child: const LokasyonApp(),
      ),
    );

    // Use pump instead of pumpAndSettle to avoid infinite animation timeouts
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify if it displays the main Discover (Keşfet) tab content
    expect(find.byType(DiscoverScreen), findsOneWidget);
  });
}
