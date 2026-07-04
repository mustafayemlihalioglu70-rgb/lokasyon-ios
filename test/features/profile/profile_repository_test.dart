import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/features/auth/data/models/user_profile_model.dart';
import 'package:lokasyon/features/profile/data/repositories_impl/profile_repository_impl.dart';
import 'package:lokasyon/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:lokasyon/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:lokasyon/features/profile/data/models/profile_cache.dart';
import 'package:lokasyon/features/social_feed/data/models/social_post_model.dart';
import 'package:lokasyon/features/discover/data/models/discover_marker_model.dart';

class MockLocalDataSource implements ProfileLocalDataSource {
  ProfileCache? mockCache;
  bool saveCalled = false;
  bool deleteCalled = false;

  @override
  Future<ProfileCache?> getProfile(String uid) async => mockCache;

  @override
  Future<void> saveProfile(ProfileCache cache) async {
    mockCache = cache;
    saveCalled = true;
  }

  @override
  Future<void> deleteProfile(String uid) async {
    deleteCalled = true;
  }

  @override
  Future<void> clearExpiredCache() async {}
}

class MockRemoteDataSource implements ProfileRemoteDataSource {
  UserProfileModel? mockProfile;
  bool updateCalled = false;
  bool uploadCalled = false;
  bool followCalled = false;
  bool unfollowCalled = false;

  @override
  Future<UserProfileModel> getProfile(String uid) async {
    if (mockProfile != null) return mockProfile!;
    throw Exception('Not found');
  }

  @override
  Future<void> updateProfile(UserProfileModel profile) async {
    mockProfile = profile;
    updateCalled = true;
  }

  @override
  Future<String> uploadAvatar({required String uid, required String filePath}) async {
    uploadCalled = true;
    return 'new_url';
  }

  @override
  Future<void> followUser({required String currentUid, required String targetUid}) async {
    followCalled = true;
  }

  @override
  Future<void> unfollowUser({required String currentUid, required String targetUid}) async {
    unfollowCalled = true;
  }

  @override
  Future<List<UserProfileModel>> getFollowers(String uid) async => [];

  @override
  Future<List<UserProfileModel>> getFollowing(String uid) async => [];

  @override
  Future<List<SocialPostModel>> getPosts(String uid) async => [];

  @override
  Future<List<DiscoverMarkerModel>> getMemories(String uid) async => [];

  @override
  Future<List<DiscoverMarkerModel>> getEvents(String uid) async => [];

  @override
  Future<List<SocialPostModel>> getSaved(String uid) async => [];
}

void main() {
  group('ProfileRepositoryImpl tests', () {
    late MockLocalDataSource local;
    late MockRemoteDataSource remote;
    late ProfileRepositoryImpl repository;

    setUp(() {
      local = MockLocalDataSource();
      remote = MockRemoteDataSource();
      repository = ProfileRepositoryImpl(
        localDataSource: local,
        remoteDataSource: remote,
        isOnlineOverride: () => true,
      );
    });

    test('should return cached profile immediately when available', () async {
      local.mockCache = ProfileCache()
        ..uid = 'u1'
        ..username = 'user1'
        ..displayName = 'User One'
        ..followersCount = 5
        ..followingCount = 10
        ..memoryCount = 2
        ..eventCount = 1
        ..postCount = 3
        ..totalLikesReceived = 15
        ..updatedAt = DateTime.now()
        ..cachedAt = DateTime.now();

      final result = await repository.getProfile('u1');

      expect(result.isSuccess, true);
      expect(result.value!.username, 'user1');
      expect(result.value!.displayName, 'User One');
    });

    test('should fetch from remote and cache if local is not available', () async {
      remote.mockProfile = UserProfileModel(
        uid: 'u2',
        username: 'user2',
        displayName: 'User Two',
        city: 'Istanbul',
        role: 'user',
        emailVerified: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        bio: 'Hello',
      );

      final result = await repository.getProfile('u2');

      expect(result.isSuccess, true);
      expect(result.value!.username, 'user2');
      expect(local.saveCalled, true);
    });

    test('should get statistics from cache if available', () async {
      local.mockCache = ProfileCache()
        ..uid = 'u1'
        ..username = 'user1'
        ..displayName = 'User One'
        ..followersCount = 5
        ..followingCount = 10
        ..memoryCount = 2
        ..eventCount = 1
        ..postCount = 3
        ..totalLikesReceived = 15
        ..updatedAt = DateTime.now()
        ..cachedAt = DateTime.now();

      final result = await repository.getStatistics('u1');

      expect(result.isSuccess, true);
      expect(result.value!.followerCount, 5);
      expect(result.value!.totalLikesReceived, 15);
    });

    test('should upload avatar and update local cache', () async {
      local.mockCache = ProfileCache()
        ..uid = 'u1'
        ..username = 'user1'
        ..displayName = 'User One'
        ..followersCount = 5
        ..followingCount = 10
        ..memoryCount = 2
        ..eventCount = 1
        ..postCount = 3
        ..totalLikesReceived = 15
        ..updatedAt = DateTime.now()
        ..cachedAt = DateTime.now();

      final result = await repository.uploadAvatar(uid: 'u1', filePath: 'temp.jpg');

      expect(result.isSuccess, true);
      expect(result.value, 'new_url');
      expect(remote.uploadCalled, true);
      expect(local.mockCache!.avatarUrl, 'new_url');
    });

    test('should toggle follow and refresh caches in background', () async {
      await repository.followUser(currentUid: 'u1', targetUid: 'u2');

      expect(remote.followCalled, true);
    });
  });
}
