import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokasyon/features/auth/domain/entities/user_profile.dart';
import 'package:lokasyon/features/auth/presentation/providers/auth_providers.dart';
import 'package:lokasyon/features/profile/domain/entities/user_statistics.dart';
import 'package:lokasyon/features/profile/presentation/screens/profile_screen.dart';
import 'package:lokasyon/features/profile/presentation/providers/profile_providers.dart';
import 'package:lokasyon/features/social_feed/domain/entities/social_post.dart';
import 'package:lokasyon/features/discover/domain/entities/discover_marker.dart';

class MockProfileState extends ProfileState {
  final UserProfile mockProfile;
  MockProfileState(this.mockProfile);

  @override
  Future<UserProfile> build(String uid) async => mockProfile;
}

class MockProfileStatisticsState extends ProfileStatisticsState {
  final UserStatistics mockStats;
  MockProfileStatisticsState(this.mockStats);

  @override
  Future<UserStatistics> build(String uid) async => mockStats;
}

class MockAuthNotifier extends AuthNotifier {
  final UserProfile? mockUser;
  MockAuthNotifier(this.mockUser);

  @override
  Future<UserProfile?> build() async => mockUser;
}

class MockProfileFollowers extends ProfileFollowers {
  final List<UserProfile> _list;
  MockProfileFollowers(this._list);

  @override
  FutureOr<List<UserProfile>> build(String uid) => _list;
}

class MockProfileFollowing extends ProfileFollowing {
  final List<UserProfile> _list;
  MockProfileFollowing(this._list);

  @override
  FutureOr<List<UserProfile>> build(String uid) => _list;
}

void main() {
  group('ProfileScreen widget tests', () {
    late UserProfile mockProfile;
    late UserStatistics mockStats;

    setUp(() {
      mockProfile = UserProfile(
        uid: 'u1',
        username: 'test_username',
        displayName: 'Test User',
        city: 'Istanbul',
        role: 'user',
        emailVerified: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        bio: 'Hello world bio',
        country: 'Turkey',
      );

      mockStats = const UserStatistics(
        followerCount: 120,
        followingCount: 80,
        memoryCount: 15,
        eventCount: 4,
        postCount: 30,
        totalLikesReceived: 450,
      );
    });

    testWidgets('should display profile details and statistics correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authNotifierProvider.overrideWith(() => MockAuthNotifier(mockProfile)),
            profileStateProvider('u1').overrideWith(() => MockProfileState(mockProfile)),
            profileStatisticsStateProvider('u1').overrideWith(() => MockProfileStatisticsState(mockStats)),
            profilePostsProvider('u1').overrideWith((ref) => <SocialPost>[]),
            profileMemoriesProvider('u1').overrideWith((ref) => <DiscoverMarker>[]),
            profileEventsProvider('u1').overrideWith((ref) => <DiscoverMarker>[]),
            profileSavedProvider('u1').overrideWith((ref) => <SocialPost>[]),
            profileFollowersProvider('u1').overrideWith(() => MockProfileFollowers([])),
            profileFollowingProvider('u1').overrideWith(() => MockProfileFollowing([])),
          ],
          child: const MaterialApp(
            home: ProfileScreen(userId: 'u1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Test User'), findsOneWidget);
      expect(find.text('@test_username'), findsOneWidget);
      expect(find.text('Hello world bio'), findsOneWidget);
      expect(find.textContaining('Istanbul'), findsOneWidget);
      expect(find.textContaining('Turkey'), findsOneWidget);

      // Check stats
      expect(find.text('120'), findsOneWidget); // Followers
      expect(find.text('80'), findsOneWidget);  // Following
      expect(find.text('30'), findsOneWidget);  // Posts
    });

    testWidgets('should open Edit Profile sheet when tapping Edit Profile button', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authNotifierProvider.overrideWith(() => MockAuthNotifier(mockProfile)),
            profileStateProvider('u1').overrideWith(() => MockProfileState(mockProfile)),
            profileStatisticsStateProvider('u1').overrideWith(() => MockProfileStatisticsState(mockStats)),
            profilePostsProvider('u1').overrideWith((ref) => <SocialPost>[]),
            profileMemoriesProvider('u1').overrideWith((ref) => <DiscoverMarker>[]),
            profileEventsProvider('u1').overrideWith((ref) => <DiscoverMarker>[]),
            profileSavedProvider('u1').overrideWith((ref) => <SocialPost>[]),
            profileFollowersProvider('u1').overrideWith(() => MockProfileFollowers([])),
            profileFollowingProvider('u1').overrideWith(() => MockProfileFollowing([])),
          ],
          child: const MaterialApp(
            home: ProfileScreen(userId: 'u1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final editButton = find.text('Profili Düzenle');
      expect(editButton, findsOneWidget);

      await tester.tap(editButton);
      await tester.pumpAndSettle();

      // Check if Edit Profile Sheet is opened
      expect(find.text('Profili Düzenle'), findsNWidgets(2)); // Title on AppBar + Bottom Sheet title
      expect(find.byType(TextField), findsNWidgets(4)); // Name, Bio, City, Country
    });
  });
}
