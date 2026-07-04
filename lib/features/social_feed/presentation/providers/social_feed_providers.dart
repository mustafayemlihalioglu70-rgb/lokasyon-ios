import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/social_post.dart';
import '../../domain/entities/story.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/feed_repository.dart';
import '../../data/datasources/feed_remote_data_source.dart';
import '../../data/datasources/feed_local_data_source.dart';
import '../../data/repositories_impl/feed_repository_impl.dart';
import '../../domain/utils/feed_ranker.dart';
import '../../../discover/presentation/providers/discover_providers.dart';

part 'social_feed_providers.g.dart';

@riverpod
FeedRepository feedRepository(FeedRepositoryRef ref) {
  return FeedRepositoryImpl(
    remoteDataSource: FeedRemoteDataSourceImpl(),
    localDataSource: FeedLocalDataSourceImpl(),
  );
}

@riverpod
class FeedNotifier extends _$FeedNotifier {
  late final FeedRepository _repository;
  bool _hasMore = true;
  dynamic _lastDoc;

  @override
  FutureOr<List<SocialPost>> build() async {
    _repository = ref.watch(feedRepositoryProvider);
    _hasMore = true;
    _lastDoc = null;
    return _fetchFeedBatch();
  }

  Future<List<SocialPost>> _fetchFeedBatch() async {
    final result = await _repository.getFeed(limit: 20, startAfter: _lastDoc);
    return result.fold(
      onSuccess: (posts) {
        if (posts.length < 20) {
          _hasMore = false;
        }
        
        final locationState = ref.read(currentLocationNotifierProvider);
        double? lat;
        double? lng;
        if (locationState.permissionGranted && locationState.position != null) {
          lat = locationState.position!.latitude;
          lng = locationState.position!.longitude;
        }

        final ranked = FeedRanker.rank(
          posts: posts,
          currentLat: lat,
          currentLng: lng,
        );

        return ranked;
      },
      onFailure: (fail) {
        throw Exception(fail.message);
      },
    );
  }

  Future<void> fetchNextPage() async {
    if (!_hasMore || state.isLoading || state.isRefreshing) return;

    state = const AsyncLoading<List<SocialPost>>().copyWithPrevious(state);

    state = await AsyncValue.guard(() async {
      final currentList = state.value ?? [];
      final nextBatch = await _fetchFeedBatch();
      return [...currentList, ...nextBatch];
    });
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      _hasMore = true;
      _lastDoc = null;
      return _fetchFeedBatch();
    });
  }

  Future<void> toggleLike(String postId) async {
    final currentList = state.value;
    if (currentList == null) return;

    final index = currentList.indexWhere((p) => p.postId == postId);
    if (index == -1) return;

    final post = currentList[index];
    final originalState = post;

    final updatedPost = post.copyWith(
      isLiked: !post.isLiked,
      likeCount: post.isLiked ? post.likeCount - 1 : post.likeCount + 1,
    );

    state = AsyncValue.data(
      List<SocialPost>.from(currentList)..[index] = updatedPost,
    );

    final res = await _repository.likePost(postId: postId, isLiked: !post.isLiked);
    if (res.isFailure) {
      final resetList = state.value;
      if (resetList != null) {
        final i = resetList.indexWhere((p) => p.postId == postId);
        if (i != -1) {
          state = AsyncValue.data(
            List<SocialPost>.from(resetList)..[i] = originalState,
          );
        }
      }
    }
  }

  Future<void> toggleSave(String postId) async {
    final currentList = state.value;
    if (currentList == null) return;

    final index = currentList.indexWhere((p) => p.postId == postId);
    if (index == -1) return;

    final post = currentList[index];
    final originalState = post;

    final updatedPost = post.copyWith(isSaved: !post.isSaved);
    state = AsyncValue.data(
      List<SocialPost>.from(currentList)..[index] = updatedPost,
    );

    final res = await _repository.savePost(postId: postId, isSaved: !post.isSaved);
    if (res.isFailure) {
      final resetList = state.value;
      if (resetList != null) {
        final i = resetList.indexWhere((p) => p.postId == postId);
        if (i != -1) {
          state = AsyncValue.data(
            List<SocialPost>.from(resetList)..[i] = originalState,
          );
        }
      }
    }
  }
}

@riverpod
class StoriesNotifier extends _$StoriesNotifier {
  late final FeedRepository _repository;

  @override
  FutureOr<List<Story>> build() async {
    _repository = ref.watch(feedRepositoryProvider);
    final res = await _repository.getStories();
    return res.fold(
      onSuccess: (stories) => stories,
      onFailure: (fail) => throw Exception(fail.message),
    );
  }

  Future<void> refreshStories() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await _repository.getStories();
      return res.fold(
        onSuccess: (stories) => stories,
        onFailure: (fail) => throw Exception(fail.message),
      );
    });
  }
}

@riverpod
class CommentsNotifier extends _$CommentsNotifier {
  late final FeedRepository _repository;

  @override
  FutureOr<List<Comment>> build(String postId) async {
    _repository = ref.watch(feedRepositoryProvider);
    final res = await _repository.getComments(postId: postId);
    return res.fold(
      onSuccess: (comments) => comments,
      onFailure: (fail) => throw Exception(fail.message),
    );
  }

  Future<void> addComment(String content, {String? parentId}) async {
    final res = await _repository.comment(postId: postId, content: content, parentId: parentId);
    res.fold(
      onSuccess: (newComment) {
        final current = state.value ?? [];
        if (parentId == null) {
          state = AsyncValue.data([newComment, ...current]);
        } else {
          state = AsyncValue.data(current.map((c) {
            if (c.commentId == parentId) {
              return c.copyWith(replies: [...c.replies, newComment]);
            }
            return c;
          }).toList());
        }
      },
      onFailure: (fail) {
        throw Exception(fail.message);
      },
    );
  }
}
