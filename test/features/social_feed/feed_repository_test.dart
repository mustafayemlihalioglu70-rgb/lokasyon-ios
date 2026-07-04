import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/features/social_feed/data/repositories_impl/feed_repository_impl.dart';
import 'package:lokasyon/features/social_feed/data/models/social_post_model.dart';
import 'package:lokasyon/features/social_feed/data/models/story_model.dart';
import 'package:lokasyon/features/social_feed/data/models/comment_model.dart';
import 'package:lokasyon/features/social_feed/data/models/feed_cache.dart';
import 'package:lokasyon/features/social_feed/data/models/story_cache.dart';
import 'package:lokasyon/features/social_feed/data/models/pending_sync_action.dart';
import 'package:lokasyon/features/social_feed/data/datasources/feed_remote_data_source.dart';
import 'package:lokasyon/features/social_feed/data/datasources/feed_local_data_source.dart';

class MockRemoteDataSource implements FeedRemoteDataSource {
  List<SocialPostModel> mockPosts = [];
  List<StoryModel> mockStories = [];
  List<CommentModel> mockComments = [];
  bool likeCalled = false;
  bool saveCalled = false;
  bool commentCalled = false;

  @override
  Future<List<SocialPostModel>> getFeed({int limit = 20, dynamic startAfter}) async => mockPosts;

  @override
  Future<List<StoryModel>> getStories() async => mockStories;

  @override
  Future<void> likePost({required String postId, required String userId, required bool isLiked}) async {
    likeCalled = true;
  }

  @override
  Future<CommentModel> addComment({
    required String postId,
    required String content,
    String? parentId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  }) async {
    commentCalled = true;
    return CommentModel(
      commentId: 'c1',
      postId: postId,
      authorId: userId,
      authorName: userName,
      content: content,
      parentId: parentId,
      createdAt: DateTime.now(),
      likeCount: 0,
    );
  }

  @override
  Future<void> deleteComment({required String postId, required String commentId}) async {}

  @override
  Future<void> savePost({required String postId, required String userId, required bool isSaved}) async {
    saveCalled = true;
  }

  @override
  Future<List<CommentModel>> getComments({required String postId}) async => mockComments;

  @override
  Future<bool> checkIsLiked({required String postId, required String userId}) async => false;

  @override
  Future<bool> checkIsSaved({required String postId, required String userId}) async => false;
}

class MockLocalDataSource implements FeedLocalDataSource {
  List<FeedCache> mockCachedFeed = [];
  List<StoryCache> mockCachedStories = [];
  List<PendingSyncAction> mockPendingActions = [];
  bool cacheFeedCalled = false;
  bool updateLikeCalled = false;
  bool updateSaveCalled = false;
  bool queueActionCalled = false;

  @override
  Future<List<FeedCache>> getCachedFeed() async => mockCachedFeed;

  @override
  Future<void> cacheFeed(List<FeedCache> posts) async {
    cacheFeedCalled = true;
    mockCachedFeed = posts;
  }

  @override
  Future<void> updatePostLikeInCache(String postId, bool isLiked) async {
    updateLikeCalled = true;
  }

  @override
  Future<void> updatePostSaveInCache(String postId, bool isSaved) async {
    updateSaveCalled = true;
  }

  @override
  Future<List<StoryCache>> getCachedStories() async => mockCachedStories;

  @override
  Future<void> cacheStories(List<StoryCache> stories) async {
    mockCachedStories = stories;
  }

  @override
  Future<void> clearStoriesCache() async {}

  @override
  Future<void> queueSyncAction(String actionType, String postId, String payload) async {
    queueActionCalled = true;
    mockPendingActions.add(
      PendingSyncAction()
        ..id = mockPendingActions.length + 1
        ..actionType = actionType
        ..postId = postId
        ..payload = payload
        ..createdAt = DateTime.now(),
    );
  }

  @override
  Future<List<PendingSyncAction>> getPendingActions() async => mockPendingActions;

  @override
  Future<void> removePendingAction(int id) async {
    mockPendingActions.removeWhere((a) => a.id == id);
  }
}

void main() {
  group('FeedRepository unit tests', () {
    late MockRemoteDataSource remote;
    late MockLocalDataSource local;
    late FeedRepositoryImpl repository;

    setUp(() {
      remote = MockRemoteDataSource();
      local = MockLocalDataSource();
      repository = FeedRepositoryImpl(
        remoteDataSource: remote,
        localDataSource: local,
        isOnlineOverride: () => true, // default to online
        currentUserIdOverride: () => 'test_user',
        currentUserNameOverride: () => 'Test User',
        currentUserAvatarOverride: () => 'https://picsum.photos/100',
      );
    });

    test('should fetch feed from remote source and cache it when online', () async {
      remote.mockPosts = [
        SocialPostModel(
          postId: 'p1',
          authorId: 'u1',
          authorName: 'User 1',
          locationId: 'loc1',
          locationName: 'Location 1',
          latitude: 41.0,
          longitude: 29.0,
          caption: 'Caption 1',
          imageUrls: ['img1'],
          likeCount: 5,
          commentCount: 2,
          visibility: 'public',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        )
      ];

      final result = await repository.getFeed();

      expect(result.isSuccess, true);
      expect(result.value!.length, 1);
      expect(result.value![0].caption, 'Caption 1');
      expect(local.cacheFeedCalled, true);
    });

    test('should load feed from cache when offline', () async {
      repository.isOnlineOverride = () => false; // offline

      local.mockCachedFeed = [
        FeedCache()
          ..postId = 'p2'
          ..authorId = 'u2'
          ..authorName = 'User 2'
          ..locationId = 'loc2'
          ..locationName = 'Location 2'
          ..latitude = 41.1
          ..longitude = 28.9
          ..caption = 'Cached Caption'
          ..imageUrls = ['img2']
          ..likeCount = 10
          ..commentCount = 1
          ..visibility = 'public'
          ..createdAt = DateTime.now()
          ..updatedAt = DateTime.now()
          ..isLiked = false
          ..isSaved = false
      ];

      final result = await repository.getFeed();

      expect(result.isSuccess, true);
      expect(result.value!.length, 1);
      expect(result.value![0].caption, 'Cached Caption');
    });

    test('should queue like action in local source when offline', () async {
      repository.isOnlineOverride = () => false; // offline

      final result = await repository.likePost(postId: 'p1', isLiked: true);

      expect(result.isSuccess, true);
      expect(local.updateLikeCalled, true);
      expect(local.queueActionCalled, true);
      expect(local.mockPendingActions.length, 1);
      expect(local.mockPendingActions[0].actionType, 'like');
    });

    test('should flush queued actions when calling syncOfflineQueue in online state', () async {
      repository.isOnlineOverride = () => true; // online

      local.mockPendingActions = [
        PendingSyncAction()
          ..id = 1
          ..actionType = 'like'
          ..postId = 'p1'
          ..payload = jsonEncode({'isLiked': true, 'userId': 'test_user'})
          ..createdAt = DateTime.now()
      ];

      final result = await repository.syncOfflineQueue();

      expect(result.isSuccess, true);
      expect(remote.likeCalled, true);
      expect(local.mockPendingActions.isEmpty, true);
    });
  });
}
