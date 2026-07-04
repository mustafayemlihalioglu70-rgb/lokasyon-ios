import 'package:isar/isar.dart';
import '../../../../core/services/isar_service.dart';
import '../models/feed_cache.dart';
import '../models/story_cache.dart';
import '../models/pending_sync_action.dart';

abstract class FeedLocalDataSource {
  Future<List<FeedCache>> getCachedFeed();
  Future<void> cacheFeed(List<FeedCache> posts);
  Future<void> updatePostLikeInCache(String postId, bool isLiked);
  Future<void> updatePostSaveInCache(String postId, bool isSaved);
  Future<List<StoryCache>> getCachedStories();
  Future<void> cacheStories(List<StoryCache> stories);
  Future<void> clearStoriesCache();
  Future<void> queueSyncAction(String actionType, String postId, String payload);
  Future<List<PendingSyncAction>> getPendingActions();
  Future<void> removePendingAction(int id);
}

class FeedLocalDataSourceImpl implements FeedLocalDataSource {
  Isar get _isar => IsarService.instance;

  @override
  Future<List<FeedCache>> getCachedFeed() async {
    return _isar.feedCaches.where().sortByCreatedAtDesc().findAll();
  }

  @override
  Future<void> cacheFeed(List<FeedCache> posts) async {
    await _isar.writeTxn(() async {
      await _isar.feedCaches.clear();
      await _isar.feedCaches.putAll(posts);
    });
  }

  @override
  Future<void> updatePostLikeInCache(String postId, bool isLiked) async {
    await _isar.writeTxn(() async {
      final post = await _isar.feedCaches.filter().postIdEqualTo(postId).findFirst();
      if (post != null) {
        post.isLiked = isLiked;
        post.likeCount = isLiked ? post.likeCount + 1 : post.likeCount - 1;
        await _isar.feedCaches.put(post);
      }
    });
  }

  @override
  Future<void> updatePostSaveInCache(String postId, bool isSaved) async {
    await _isar.writeTxn(() async {
      final post = await _isar.feedCaches.filter().postIdEqualTo(postId).findFirst();
      if (post != null) {
        post.isSaved = isSaved;
        await _isar.feedCaches.put(post);
      }
    });
  }

  @override
  Future<List<StoryCache>> getCachedStories() async {
    final tenMinAgo = DateTime.now().subtract(const Duration(minutes: 10));
    final now = DateTime.now();
    return _isar.storyCaches
        .filter()
        .expiresAtGreaterThan(now)
        .cachedAtGreaterThan(tenMinAgo)
        .findAll();
  }

  @override
  Future<void> cacheStories(List<StoryCache> stories) async {
    await _isar.writeTxn(() async {
      await _isar.storyCaches.clear();
      await _isar.storyCaches.putAll(stories);
    });
  }

  @override
  Future<void> clearStoriesCache() async {
    await _isar.writeTxn(() async {
      await _isar.storyCaches.clear();
    });
  }

  @override
  Future<void> queueSyncAction(String actionType, String postId, String payload) async {
    final action = PendingSyncAction()
      ..actionType = actionType
      ..postId = postId
      ..payload = payload
      ..createdAt = DateTime.now();

    await _isar.writeTxn(() async {
      await _isar.pendingSyncActions.put(action);
    });
  }

  @override
  Future<List<PendingSyncAction>> getPendingActions() async {
    return _isar.pendingSyncActions.where().sortByCreatedAt().findAll();
  }

  @override
  Future<void> removePendingAction(int id) async {
    await _isar.writeTxn(() async {
      await _isar.pendingSyncActions.delete(id);
    });
  }
}
