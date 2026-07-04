import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/social_post.dart';
import '../../domain/entities/feed_attachment.dart';
import '../../domain/entities/story.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/feed_repository.dart';
import '../datasources/feed_remote_data_source.dart';
import '../datasources/feed_local_data_source.dart';
import '../models/feed_cache.dart';
import '../models/story_cache.dart';
import '../models/comment_model.dart';
import '../models/pending_sync_action.dart';

class FeedRepositoryImpl implements FeedRepository {
  final FeedRemoteDataSource remoteDataSource;
  final FeedLocalDataSource localDataSource;
  
  bool Function()? isOnlineOverride;
  String? Function()? currentUserIdOverride;
  String? Function()? currentUserNameOverride;
  String? Function()? currentUserAvatarOverride;

  FeedRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    this.isOnlineOverride,
    this.currentUserIdOverride,
    this.currentUserNameOverride,
    this.currentUserAvatarOverride,
  });

  Future<bool> _isOnline() async {
    if (isOnlineOverride != null) return isOnlineOverride!();
    try {
      final result = await InternetAddress.lookup('example.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  String? get _currentUserId => currentUserIdOverride != null ? currentUserIdOverride!() : FirebaseAuth.instance.currentUser?.uid;

  Future<String> _resolveUserName() async {
    if (currentUserNameOverride != null) return currentUserNameOverride!() ?? 'Kullanıcı';
    try {
      final uid = _currentUserId;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          final displayName = data['displayName'] as String?;
          if (displayName != null && displayName.trim().isNotEmpty) {
            return displayName;
          }
          final username = data['username'] as String?;
          if (username != null && username.trim().isNotEmpty) {
            return username;
          }
        }
      }
    } catch (_) {}
    try {
      final user = FirebaseAuth.instance.currentUser;
      return user?.displayName ?? user?.email ?? 'Kullanıcı';
    } catch (_) {
      return 'Anonim';
    }
  }

  Future<String?> _resolveUserAvatar() async {
    if (currentUserAvatarOverride != null) return currentUserAvatarOverride!();
    try {
      final uid = _currentUserId;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final avatar = doc.data()!['avatarUrl'] as String?;
          if (avatar != null && avatar.isNotEmpty) {
            return avatar;
          }
        }
      }
    } catch (_) {}
    try {
      return FirebaseAuth.instance.currentUser?.photoURL;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<SocialPost>, Failure>> getFeed({
    int limit = 20,
    dynamic startAfter,
  }) async {
    try {
      final online = await _isOnline();
      final uid = _currentUserId;

      if (online) {
        LoggerService.d('Feed fetched from Firestore (online)');
        final models = await remoteDataSource.getFeed(
          limit: limit,
          startAfter: startAfter as DocumentSnapshot?,
        );

        // Check likes and saves status for each post
        final List<SocialPost> entities = [];
        for (final m in models) {
          bool liked = false;
          bool saved = false;
          
          if (uid != null) {
            liked = await remoteDataSource.checkIsLiked(postId: m.postId, userId: uid);
            saved = await remoteDataSource.checkIsSaved(postId: m.postId, userId: uid);
          }

          entities.add(m.toEntity(isLiked: liked, isSaved: saved));
        }

        // Cache the feed in Isar (only top level page to prevent excessive local bloat)
        if (startAfter == null) {
          final cacheList = entities.map((e) => _toCache(e)).toList();
          await localDataSource.cacheFeed(cacheList);
        }

        return Success(entities);
      } else {
        LoggerService.d('Feed loaded from local Isar cache (offline)');
        final cached = await localDataSource.getCachedFeed();
        final entities = cached.map((c) => _fromCache(c)).toList();
        return Success(entities);
      }
    } catch (e, stack) {
      LoggerService.e('Failed to fetch feed posts', e, stack);
      return const FailureResult(ServerFailure('Akış yüklenemedi.'));
    }
  }

  @override
  Future<Result<List<Story>, Failure>> getStories() async {
    try {
      final online = await _isOnline();
      
      if (online) {
        final models = await remoteDataSource.getStories();
        final entities = models.map((m) => m.toEntity()).toList();
        
        // Cache in Isar with a 10-minute TTL
        final cacheList = entities.map((e) {
          return StoryCache()
            ..storyId = e.storyId
            ..authorId = e.authorId
            ..authorName = e.authorName
            ..authorAvatarUrl = e.authorAvatarUrl
            ..type = e.type.name
            ..mediaUrls = e.mediaUrls
            ..createdAt = e.createdAt
            ..expiresAt = e.expiresAt
            ..locationId = e.locationId
            ..locationName = e.locationName
            ..cachedAt = DateTime.now();
        }).toList();
        
        await localDataSource.cacheStories(cacheList);
        return Success(entities);
      } else {
        LoggerService.d('Stories loaded from local Isar cache');
        final cached = await localDataSource.getCachedStories();
        final entities = cached.map((c) {
          return Story(
            storyId: c.storyId,
            authorId: c.authorId,
            authorName: c.authorName,
            authorAvatarUrl: c.authorAvatarUrl,
            type: StoryType.values.firstWhere((t) => t.name == c.type, orElse: () => StoryType.user),
            mediaUrls: c.mediaUrls,
            createdAt: c.createdAt,
            expiresAt: c.expiresAt,
            locationId: c.locationId,
            locationName: c.locationName,
          );
        }).toList();
        return Success(entities);
      }
    } catch (e, stack) {
      LoggerService.e('Failed to load stories', e, stack);
      return const FailureResult(ServerFailure('Hikayeler yüklenemedi.'));
    }
  }

  @override
  Future<Result<void, Failure>> likePost({
    required String postId,
    required bool isLiked,
  }) async {
    try {
      final uid = _currentUserId;
      if (uid == null) return const FailureResult(UnknownFailure('Lütfen giriş yapın.'));

      // 1. Update local cache immediately
      await localDataSource.updatePostLikeInCache(postId, isLiked);

      final online = await _isOnline();
      if (online) {
        await remoteDataSource.likePost(postId: postId, userId: uid, isLiked: isLiked);
        // Sync queue in background
        unawaited(syncOfflineQueue());
      } else {
        // Queue action for later
        final payload = jsonEncode({'isLiked': isLiked, 'userId': uid});
        await localDataSource.queueSyncAction('like', postId, payload);
      }
      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to like post', e, stack);
      return const FailureResult(ServerFailure('Beğeni kaydedilemedi.'));
    }
  }

  @override
  Future<Result<Comment, Failure>> comment({
    required String postId,
    required String content,
    String? parentId,
  }) async {
    try {
      final uid = _currentUserId;
      if (uid == null) return const FailureResult(UnknownFailure('Lütfen giriş yapın.'));
      final uname = await _resolveUserName();
      final uavatar = await _resolveUserAvatar();

      final online = await _isOnline();
      if (online) {
        final model = await remoteDataSource.addComment(
          postId: postId,
          content: content,
          parentId: parentId,
          userId: uid,
          userName: uname,
          userAvatarUrl: uavatar,
        );
        // Sync queue in background
        unawaited(syncOfflineQueue());
        return Success(model.toEntity());
      } else {
        // Queue comment creation offline
        final payload = jsonEncode({
          'content': content,
          'parentId': parentId,
          'userId': uid,
          'userName': uname,
          'userAvatarUrl': uavatar,
        });
        await localDataSource.queueSyncAction('comment', postId, payload);
        
        // Return local temporary mock comment
        final tempComment = Comment(
          commentId: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          postId: postId,
          authorId: uid,
          authorName: uname,
          authorAvatarUrl: uavatar,
          content: content,
          parentId: parentId,
          createdAt: DateTime.now(),
        );
        return Success(tempComment);
      }
    } catch (e, stack) {
      LoggerService.e('Failed to add comment', e, stack);
      return const FailureResult(ServerFailure('Yorum eklenemedi.'));
    }
  }

  @override
  Future<Result<void, Failure>> savePost({
    required String postId,
    required bool isSaved,
  }) async {
    try {
      final uid = _currentUserId;
      if (uid == null) return const FailureResult(UnknownFailure('Lütfen giriş yapın.'));

      // Update cache
      await localDataSource.updatePostSaveInCache(postId, isSaved);

      final online = await _isOnline();
      if (online) {
        await remoteDataSource.savePost(postId: postId, userId: uid, isSaved: isSaved);
        unawaited(syncOfflineQueue());
      } else {
        final payload = jsonEncode({'isSaved': isSaved, 'userId': uid});
        await localDataSource.queueSyncAction('save', postId, payload);
      }
      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to save post', e, stack);
      return const FailureResult(ServerFailure('Gönderi kaydedilemedi.'));
    }
  }

  @override
  Future<Result<List<Comment>, Failure>> getComments({required String postId}) async {
    try {
      final online = await _isOnline();
      if (!online) {
        // Comments do not have local schema cached permanently, so return empty when offline
        return const Success([]);
      }

      final models = await remoteDataSource.getComments(postId: postId);
      
      // Separate top-level comments and replies
      final Map<String, List<Comment>> repliesMap = {};
      final List<CommentModel> topLevelModels = [];

      for (final m in models) {
        if (m.parentId != null) {
          final list = repliesMap[m.parentId!] ?? [];
          list.add(m.toEntity());
          repliesMap[m.parentId!] = list;
        } else {
          topLevelModels.add(m);
        }
      }

      // Construct nested comments list (depth 2)
      final List<Comment> result = [];
      for (final m in topLevelModels) {
        final replies = repliesMap[m.commentId] ?? [];
        // Sort replies newest first or oldest depending on preference (we sort oldest first for replies to read chronologically)
        replies.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        result.add(m.toEntity(replies: replies));
      }

      return Success(result);
    } catch (e, stack) {
      LoggerService.e('Failed to get comments', e, stack);
      return const FailureResult(ServerFailure('Yorumlar yüklenemedi.'));
    }
  }

  @override
  Future<Result<void, Failure>> syncOfflineQueue() async {
    try {
      final online = await _isOnline();
      if (!online) return const Success(null);

      final actions = await localDataSource.getPendingActions();
      if (actions.isEmpty) return const Success(null);

      LoggerService.i('Flushing offline synchronization queue (${actions.length} actions)');

      final actionsCopy = List<PendingSyncAction>.from(actions);

      for (final act in actionsCopy) {
        try {
          final payloadData = jsonDecode(act.payload) as Map<String, dynamic>;
          if (act.actionType == 'like') {
            final isLiked = payloadData['isLiked'] as bool;
            final userId = payloadData['userId'] as String;
            await remoteDataSource.likePost(postId: act.postId, userId: userId, isLiked: isLiked);
          } else if (act.actionType == 'save') {
            final isSaved = payloadData['isSaved'] as bool;
            final userId = payloadData['userId'] as String;
            await remoteDataSource.savePost(postId: act.postId, userId: userId, isSaved: isSaved);
          } else if (act.actionType == 'comment') {
            final content = payloadData['content'] as String;
            final parentId = payloadData['parentId'] as String?;
            final userId = payloadData['userId'] as String;
            final userName = payloadData['userName'] as String;
            final userAvatarUrl = payloadData['userAvatarUrl'] as String?;
            await remoteDataSource.addComment(
              postId: act.postId,
              content: content,
              parentId: parentId,
              userId: userId,
              userName: userName,
              userAvatarUrl: userAvatarUrl,
            );
          }
          // Remove from local queue if action completed successfully
          await localDataSource.removePendingAction(act.id);
        } catch (e, stack) {
          LoggerService.w('Sync queue action failed, keeping in queue', e, stack);
          // Stop queue sync on error to keep processing chronological
          break;
        }
      }
      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to sync offline queue', e, stack);
      return const FailureResult(ServerFailure('Çevrimdışı senkronizasyon başarısız.'));
    }
  }

  // Model Conversions
  FeedCache _toCache(SocialPost post) {
    return FeedCache()
      ..postId = post.postId
      ..authorId = post.authorId
      ..authorName = post.authorName
      ..authorAvatarUrl = post.authorAvatarUrl
      ..locationId = post.locationId
      ..locationName = post.locationName
      ..latitude = post.latitude
      ..longitude = post.longitude
      ..caption = post.caption
      ..imageUrls = post.attachments.map((a) => a.url).toList()
      ..likeCount = post.likeCount
      ..commentCount = post.commentCount
      ..visibility = post.visibility
      ..createdAt = post.createdAt
      ..updatedAt = post.updatedAt
      ..isLiked = post.isLiked
      ..isSaved = post.isSaved
      ..cachedAt = DateTime.now();
  }

  SocialPost _fromCache(FeedCache c) {
    return SocialPost(
      postId: c.postId,
      authorId: c.authorId,
      authorName: c.authorName,
      authorAvatarUrl: c.authorAvatarUrl,
      locationId: c.locationId,
      locationName: c.locationName,
      latitude: c.latitude,
      longitude: c.longitude,
      caption: c.caption,
      attachments: c.imageUrls
          .map((url) => FeedAttachment(url: url, type: AttachmentType.image))
          .toList(),
      likeCount: c.likeCount,
      commentCount: c.commentCount,
      visibility: c.visibility,
      createdAt: c.createdAt,
      updatedAt: c.updatedAt,
      isLiked: c.isLiked,
      isSaved: c.isSaved,
    );
  }
}
