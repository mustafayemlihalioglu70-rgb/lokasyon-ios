import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/data/models/user_profile_mapper.dart';
import '../../domain/entities/user_statistics.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../data/datasources/profile_local_data_source.dart';
import '../../data/datasources/profile_remote_data_source.dart';
import '../../data/repositories_impl/profile_repository_impl.dart';
import '../../../social_feed/domain/entities/social_post.dart';
import '../../../discover/domain/entities/discover_marker.dart';

part 'profile_providers.g.dart';

@riverpod
ProfileLocalDataSource profileLocalDataSource(ProfileLocalDataSourceRef ref) {
  return ProfileLocalDataSourceImpl();
}

@riverpod
ProfileRemoteDataSource profileRemoteDataSource(ProfileRemoteDataSourceRef ref) {
  return ProfileRemoteDataSourceImpl();
}

@riverpod
ProfileRepository profileRepository(ProfileRepositoryRef ref) {
  return ProfileRepositoryImpl(
    localDataSource: ref.watch(profileLocalDataSourceProvider),
    remoteDataSource: ref.watch(profileRemoteDataSourceProvider),
  );
}

@riverpod
class ProfileState extends _$ProfileState {
  @override
  FutureOr<UserProfile> build(String uid) async {
    if (uid.isEmpty) {
      return UserProfile(
        uid: '',
        username: '',
        displayName: '',
        city: '',
        role: 'user',
        emailVerified: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
    final repo = ref.watch(profileRepositoryProvider);
    
    // 1. Try cache first
    final cachedResult = await repo.getProfile(uid);
    UserProfile? cachedUser;
    cachedResult.fold(
      onSuccess: (user) => cachedUser = user,
      onFailure: (_) => null,
    );

    // 2. Fetch remote in background
    unawaited(_refreshProfile(uid));

    if (cachedUser != null) {
      return cachedUser!;
    }
    
    final remoteRes = await repo.getProfile(uid);
    return remoteRes.fold(
      onSuccess: (user) => user,
      onFailure: (fail) => throw Exception(fail.message),
    );
  }

  Future<void> _refreshProfile(String uid) async {
    if (uid.isEmpty) return;
    try {
      final repo = ref.read(profileRepositoryProvider);
      await Future<void>.delayed(Duration.zero);
      final remoteModel = await ref.read(profileRemoteDataSourceProvider).getProfile(uid);
      final userEntity = UserProfileMapper.toEntity(remoteModel);
      
      // Update cache in repository
      await repo.getProfile(uid);
      
      state = AsyncValue.data(userEntity);
    } catch (_) {}
  }

  Future<void> updateProfileBioAndDetails({
    required String displayName,
    required String bio,
    required String city,
    required String country,
  }) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    state = const AsyncValue.loading();

    final updated = currentUser.copyWith(
      displayName: displayName.trim(),
      bio: bio.trim(),
      city: city.trim(),
      country: country.trim(),
      updatedAt: DateTime.now(),
    );

    final res = await ref.read(profileRepositoryProvider).updateProfile(updated);
    res.fold(
      onSuccess: (_) => state = AsyncValue.data(updated),
      onFailure: (fail) => state = AsyncValue.error(fail, StackTrace.current),
    );
  }

  Future<void> updateAvatar(String filePath) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final res = await ref.read(profileRepositoryProvider).uploadAvatar(uid: uid, filePath: filePath);
    res.fold(
      onSuccess: (url) {
        final updated = currentUser.copyWith(
          avatarUrl: url,
          avatarUrlThumbnail: url,
          avatarUrlMedium: url,
        );
        state = AsyncValue.data(updated);
      },
      onFailure: (fail) {
        state = AsyncValue.data(currentUser);
      },
    );
  }
}

@riverpod
class ProfileStatisticsState extends _$ProfileStatisticsState {
  @override
  FutureOr<UserStatistics> build(String uid) async {
    if (uid.isEmpty) {
      return const UserStatistics(
        followerCount: 0,
        followingCount: 0,
        memoryCount: 0,
        eventCount: 0,
        postCount: 0,
        totalLikesReceived: 0,
      );
    }
    final repo = ref.watch(profileRepositoryProvider);
    
    final cachedResult = await repo.getStatistics(uid);
    UserStatistics? cachedStats;
    cachedResult.fold(
      onSuccess: (stats) => cachedStats = stats,
      onFailure: (_) => null,
    );

    unawaited(_refreshStats(uid));

    if (cachedStats != null) {
      return cachedStats!;
    }

    final remoteRes = await repo.getStatistics(uid);
    return remoteRes.fold(
      onSuccess: (stats) => stats,
      onFailure: (fail) => throw Exception(fail.message),
    );
  }

  Future<void> _refreshStats(String uid) async {
    if (uid.isEmpty) return;
    try {
      await Future<void>.delayed(Duration.zero);
      final remoteModel = await ref.read(profileRemoteDataSourceProvider).getProfile(uid);
      final stats = UserProfileMapper.toStatisticsEntity(remoteModel);
      state = AsyncValue.data(stats);
    } catch (_) {}
  }

  void updateState(UserStatistics newStats) {
    state = AsyncValue.data(newStats);
  }
}

@riverpod
class ProfileFollowAction extends _$ProfileFollowAction {
  @override
  FutureOr<void> build() {}

  Future<void> toggleFollow({
    required String currentUid,
    required String targetUid,
    required bool isFollowing,
  }) async {
    // 1. Capture previous states for rollback
    final previousTargetStats = ref.read(profileStatisticsStateProvider(targetUid)).value;
    final previousFollowingList = ref.read(profileFollowingProvider(currentUid)).value;
    final targetProfile = ref.read(profileStateProvider(targetUid)).value;

    // 2. Perform optimistic updates
    if (previousTargetStats != null) {
      final updatedStats = previousTargetStats.copyWith(
        followerCount: isFollowing
            ? (previousTargetStats.followerCount - 1).clamp(0, 999999)
            : previousTargetStats.followerCount + 1,
      );
      ref.read(profileStatisticsStateProvider(targetUid).notifier).updateState(updatedStats);
    }

    if (previousFollowingList != null) {
      final List<UserProfile> updatedFollowing;
      if (isFollowing) {
        updatedFollowing = previousFollowingList.where((u) => u.uid != targetUid).toList();
      } else {
        final newUser = targetProfile ?? UserProfile(
          uid: targetUid,
          username: 'loading...',
          displayName: 'Loading...',
          city: '',
          role: 'user',
          emailVerified: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        updatedFollowing = [...previousFollowingList, newUser];
      }
      ref.read(profileFollowingProvider(currentUid).notifier).updateState(updatedFollowing);
    }

    // 3. Make remote network call
    final repo = ref.read(profileRepositoryProvider);
    final res = isFollowing
        ? await repo.unfollowUser(currentUid: currentUid, targetUid: targetUid)
        : await repo.followUser(currentUid: currentUid, targetUid: targetUid);

    res.fold(
      onSuccess: (_) {
        state = const AsyncValue.data(null);
        ref.invalidate(profileStatisticsStateProvider(currentUid));
        ref.invalidate(profileStatisticsStateProvider(targetUid));
        ref.invalidate(profileFollowingProvider(currentUid));
      },
      onFailure: (fail) {
        // 4. Rollback to original state on failure
        if (previousTargetStats != null) {
          ref.read(profileStatisticsStateProvider(targetUid).notifier).updateState(previousTargetStats);
        }
        if (previousFollowingList != null) {
          ref.read(profileFollowingProvider(currentUid).notifier).updateState(previousFollowingList);
        }
        state = AsyncValue.error(fail, StackTrace.current);
      },
    );
  }
}

// Lazy loaded tab content providers
@riverpod
FutureOr<List<SocialPost>> profilePosts(ProfilePostsRef ref, String uid) async {
  final res = await ref.watch(profileRepositoryProvider).getPosts(uid);
  return res.fold(
    onSuccess: (posts) => posts,
    onFailure: (fail) => throw Exception(fail.message),
  );
}

@riverpod
FutureOr<List<DiscoverMarker>> profileMemories(ProfileMemoriesRef ref, String uid) async {
  final res = await ref.watch(profileRepositoryProvider).getMemories(uid);
  return res.fold(
    onSuccess: (memories) => memories,
    onFailure: (fail) => throw Exception(fail.message),
  );
}

@riverpod
FutureOr<List<DiscoverMarker>> profileEvents(ProfileEventsRef ref, String uid) async {
  final res = await ref.watch(profileRepositoryProvider).getEvents(uid);
  return res.fold(
    onSuccess: (events) => events,
    onFailure: (fail) => throw Exception(fail.message),
  );
}

@riverpod
FutureOr<List<SocialPost>> profileSaved(ProfileSavedRef ref, String uid) async {
  final res = await ref.watch(profileRepositoryProvider).getSaved(uid);
  return res.fold(
    onSuccess: (posts) => posts,
    onFailure: (fail) => throw Exception(fail.message),
  );
}

@riverpod
class ProfileFollowers extends _$ProfileFollowers {
  @override
  FutureOr<List<UserProfile>> build(String uid) async {
    final res = await ref.watch(profileRepositoryProvider).getFollowers(uid);
    return res.fold(
      onSuccess: (list) => list,
      onFailure: (fail) => throw Exception(fail.message),
    );
  }

  void updateState(List<UserProfile> newList) {
    state = AsyncValue.data(newList);
  }
}

@riverpod
class ProfileFollowing extends _$ProfileFollowing {
  @override
  FutureOr<List<UserProfile>> build(String uid) async {
    final res = await ref.watch(profileRepositoryProvider).getFollowing(uid);
    return res.fold(
      onSuccess: (list) => list,
      onFailure: (fail) => throw Exception(fail.message),
    );
  }

  void updateState(List<UserProfile> newList) {
    state = AsyncValue.data(newList);
  }
}
