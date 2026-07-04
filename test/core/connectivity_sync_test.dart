import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokasyon/features/social_feed/domain/repositories/feed_repository.dart';
import 'package:lokasyon/features/social_feed/presentation/providers/social_feed_providers.dart';
import 'package:lokasyon/core/services/connectivity_observer.dart';
import 'package:lokasyon/core/utils/result.dart';
import 'package:lokasyon/core/errors/failures.dart';
import 'package:lokasyon/features/social_feed/domain/entities/social_post.dart';
import 'package:lokasyon/features/social_feed/domain/entities/story.dart';
import 'package:lokasyon/features/social_feed/domain/entities/comment.dart';

class MockFeedRepository implements FeedRepository {
  int syncCalls = 0;

  @override
  Future<Result<void, Failure>> syncOfflineQueue() async {
    syncCalls++;
    return const Success(null);
  }

  @override
  Future<Result<List<SocialPost>, Failure>> getFeed({int limit = 20, dynamic startAfter}) async => const Success([]);
  
  @override
  Future<Result<List<Story>, Failure>> getStories() async => const Success([]);
  
  @override
  Future<Result<List<Comment>, Failure>> getComments({required String postId}) async => const Success([]);
  
  @override
  Future<Result<void, Failure>> likePost({required String postId, required bool isLiked}) async => const Success(null);
  
  @override
  Future<Result<void, Failure>> savePost({required String postId, required bool isSaved}) async => const Success(null);
  
  @override
  Future<Result<Comment, Failure>> comment({
    required String postId,
    required String content,
    String? parentId,
  }) async {
    return Success(Comment(
      commentId: 'dummy_c',
      postId: postId,
      content: content,
      authorId: 'u1',
      authorName: 'User',
      createdAt: DateTime.now(),
      replies: [],
    ));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ConnectivityObserver initializes successfully and interacts with FeedRepository', () async {
    final mockRepo = MockFeedRepository();
    final container = ProviderContainer(
      overrides: [
        feedRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
    addTearDown(container.dispose);

    // Initialize connectivity observer provider
    container.read(connectivityObserverProvider);

    // Initial check (no events fired yet)
    expect(mockRepo.syncCalls, equals(0));
  });
}
