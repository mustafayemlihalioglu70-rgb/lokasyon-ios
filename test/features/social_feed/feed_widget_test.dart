import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokasyon/features/social_feed/domain/entities/social_post.dart';
import 'package:lokasyon/features/social_feed/domain/entities/feed_attachment.dart';
import 'package:lokasyon/features/social_feed/domain/entities/story.dart';
import 'package:lokasyon/features/social_feed/presentation/providers/social_feed_providers.dart';
import 'package:lokasyon/features/social_feed/presentation/widgets/feed_card.dart';
import 'package:lokasyon/features/social_feed/presentation/widgets/stories_bar.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'dart:async';
import 'package:lokasyon/features/profile/presentation/providers/profile_prefetch_provider.dart';

class MockProfilePrefetch extends ProfilePrefetch {
  @override
  void build() {}

  @override
  Future<void> prefetch(String uid) async {}
}

class MockStoriesNotifier extends StoriesNotifier {
  final List<Story> _stories;
  MockStoriesNotifier(this._stories);

  @override
  FutureOr<List<Story>> build() => _stories;
}

void main() {
  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  group('Social Feed UI widgets tests', () {
    final mockPost = SocialPost(
      postId: 'post_123',
      authorId: 'auth_1',
      authorName: 'Test Author',
      locationId: 'loc_123',
      locationName: 'Historic Mosque',
      latitude: 41.0082,
      longitude: 28.9784,
      caption: 'Enjoying Istanbul Historic Peninsula!',
      attachments: const [
        FeedAttachment(url: 'https://picsum.photos/200', type: AttachmentType.image)
      ],
      likeCount: 15,
      commentCount: 4,
      visibility: 'public',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      updatedAt: DateTime.now(),
      isLiked: false,
      isSaved: false,
    );

    final mockStory = Story(
      storyId: 'story_1',
      authorId: 'auth_1',
      authorName: 'Test Author',
      type: StoryType.user,
      mediaUrls: const ['https://picsum.photos/300'],
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    );

    testWidgets('StoriesBar displays story author names', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storiesNotifierProvider.overrideWith(() => MockStoriesNotifier([mockStory])),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: StoriesBar(),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Test Author'), findsOneWidget);
    });

    testWidgets('FeedCard displays header details, caption, and actions', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profilePrefetchProvider.overrideWith(() => MockProfilePrefetch()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  FeedCard(post: mockPost),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Test Author'), findsOneWidget);
      expect(find.text('Historic Mosque'), findsOneWidget);
      expect(find.textContaining('Enjoying Istanbul'), findsOneWidget);
      expect(find.text('15 beğeni'), findsOneWidget);
      expect(find.text('4 yorumun tümünü gör'), findsOneWidget);
    });

    testWidgets('Tapping map action in FeedCard triggers map camera animates', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profilePrefetchProvider.overrideWith(() => MockProfilePrefetch()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  FeedCard(post: mockPost),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pump();

      final mapIconFinder = find.byIcon(Icons.pin_drop_outlined);
      expect(mapIconFinder, findsOneWidget);
      
      await tester.ensureVisible(mapIconFinder);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(mapIconFinder);
      await tester.pump(const Duration(milliseconds: 500));
    });
  });
}
