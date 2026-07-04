import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/services/logger_service.dart';
import '../../../auth/data/models/user_profile_mapper.dart';
import '../../../auth/data/models/user_profile_model.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../social_feed/domain/entities/social_post.dart';
import '../../../discover/domain/entities/discover_marker.dart';
import '../../domain/entities/user_statistics.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_data_source.dart';
import '../datasources/profile_remote_data_source.dart';
import '../models/profile_cache.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource localDataSource;
  final ProfileRemoteDataSource remoteDataSource;
  final Connectivity _connectivity = Connectivity();
  final bool Function()? isOnlineOverride;

  ProfileRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    this.isOnlineOverride,
  });

  Future<bool> _isOnline() async {
    if (isOnlineOverride != null) return isOnlineOverride!();
    final status = await _connectivity.checkConnectivity();
    return status.isNotEmpty && !status.contains(ConnectivityResult.none);
  }

  UserProfile _profileFromCache(ProfileCache cache) {
    return UserProfile(
      uid: cache.uid,
      username: cache.username,
      displayName: cache.displayName,
      avatarUrl: cache.avatarUrl,
      avatarUrlThumbnail: cache.avatarUrlThumbnail,
      avatarUrlMedium: cache.avatarUrlMedium,
      city: cache.city ?? '',
      role: 'user',
      emailVerified: true,
      createdAt: cache.updatedAt,
      updatedAt: cache.updatedAt,
      bio: cache.bio,
      country: cache.country,
    );
  }

  UserStatistics _statsFromCache(ProfileCache cache) {
    return UserStatistics(
      followerCount: cache.followersCount,
      followingCount: cache.followingCount,
      memoryCount: cache.memoryCount,
      eventCount: cache.eventCount,
      postCount: cache.postCount,
      totalLikesReceived: cache.totalLikesReceived,
    );
  }

  Future<void> _syncCacheIfNeeded(ProfileCache? existing, UserProfileModel remote) async {
    bool needsUpdate = false;
    final cache = existing ?? (ProfileCache()..uid = remote.uid);

    if (existing == null) {
      cache.username = remote.username;
      cache.displayName = remote.displayName;
      cache.bio = remote.bio;
      cache.avatarUrl = remote.avatarUrl;
      cache.avatarUrlThumbnail = remote.avatarUrlThumbnail;
      cache.avatarUrlMedium = remote.avatarUrlMedium;
      cache.city = remote.city;
      cache.country = remote.country;
      cache.followersCount = remote.followersCount;
      cache.followingCount = remote.followingCount;
      cache.memoryCount = remote.memoryCount;
      cache.eventCount = remote.eventCount;
      cache.postCount = remote.postCount;
      cache.totalLikesReceived = remote.totalLikesReceived;
      cache.updatedAt = remote.updatedAt;
      needsUpdate = true;
    } else {
      if (cache.username != remote.username) {
        cache.username = remote.username;
        needsUpdate = true;
      }
      if (cache.displayName != remote.displayName) {
        cache.displayName = remote.displayName;
        needsUpdate = true;
      }
      if (cache.bio != remote.bio) {
        cache.bio = remote.bio;
        needsUpdate = true;
      }
      if (cache.avatarUrl != remote.avatarUrl) {
        cache.avatarUrl = remote.avatarUrl;
        needsUpdate = true;
      }
      if (cache.avatarUrlThumbnail != remote.avatarUrlThumbnail) {
        cache.avatarUrlThumbnail = remote.avatarUrlThumbnail;
        needsUpdate = true;
      }
      if (cache.avatarUrlMedium != remote.avatarUrlMedium) {
        cache.avatarUrlMedium = remote.avatarUrlMedium;
        needsUpdate = true;
      }
      if (cache.city != remote.city) {
        cache.city = remote.city;
        needsUpdate = true;
      }
      if (cache.country != remote.country) {
        cache.country = remote.country;
        needsUpdate = true;
      }
      if (cache.followersCount != remote.followersCount) {
        cache.followersCount = remote.followersCount;
        needsUpdate = true;
      }
      if (cache.followingCount != remote.followingCount) {
        cache.followingCount = remote.followingCount;
        needsUpdate = true;
      }
      if (cache.memoryCount != remote.memoryCount) {
        cache.memoryCount = remote.memoryCount;
        needsUpdate = true;
      }
      if (cache.eventCount != remote.eventCount) {
        cache.eventCount = remote.eventCount;
        needsUpdate = true;
      }
      if (cache.postCount != remote.postCount) {
        cache.postCount = remote.postCount;
        needsUpdate = true;
      }
      if (cache.totalLikesReceived != remote.totalLikesReceived) {
        cache.totalLikesReceived = remote.totalLikesReceived;
        needsUpdate = true;
      }
      final remoteUpdatedAt = remote.updatedAt;
      if (cache.updatedAt != remoteUpdatedAt) {
        cache.updatedAt = remoteUpdatedAt;
        needsUpdate = true;
      }
    }

    if (needsUpdate) {
      cache.cachedAt = DateTime.now();
      await localDataSource.saveProfile(cache);
      LoggerService.i('Profile Cache updated with modified fields.');
    }
  }

  @override
  Future<Result<UserProfile, Failure>> getProfile(String uid) async {
    try {
      // 1. Try to read from local cache
      final cached = await localDataSource.getProfile(uid);
      if (cached != null) {
        return Success(_profileFromCache(cached));
      }

      // 2. Fetch remote if not cached
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('Çevrimdışısınız ve önbelleğe alınmış profil bulunamadı.'));
      }

      final remoteModel = await remoteDataSource.getProfile(uid);
      await _syncCacheIfNeeded(null, remoteModel);
      return Success(UserProfileMapper.toEntity(remoteModel));
    } catch (e, stack) {
      LoggerService.e('Failed to get profile', e, stack);
      return const FailureResult(ServerFailure('Profil bilgisi alınamadı.'));
    }
  }

  @override
  Future<Result<UserStatistics, Failure>> getStatistics(String uid) async {
    try {
      final cached = await localDataSource.getProfile(uid);
      if (cached != null) {
        return Success(_statsFromCache(cached));
      }

      final online = await _isOnline();
      if (!online) {
        return const Success(UserStatistics(
          followerCount: 0,
          followingCount: 0,
          memoryCount: 0,
          eventCount: 0,
          postCount: 0,
          totalLikesReceived: 0,
        ));
      }

      final remoteModel = await remoteDataSource.getProfile(uid);
      await _syncCacheIfNeeded(null, remoteModel);
      return Success(UserProfileMapper.toStatisticsEntity(remoteModel));
    } catch (e, stack) {
      LoggerService.e('Failed to get statistics', e, stack);
      return const FailureResult(ServerFailure('İstatistikler alınamadı.'));
    }
  }

  @override
  Future<Result<void, Failure>> updateProfile(UserProfile profile) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('Profilinizi güncellemek için internet bağlantısı gerekiyor.'));
      }

      final model = UserProfileMapper.fromEntity(profile);
      await remoteDataSource.updateProfile(model);

      // Refresh local cache with latest data
      final cached = await localDataSource.getProfile(profile.uid);
      await _syncCacheIfNeeded(cached, model);

      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to update profile', e, stack);
      return const FailureResult(ProfileUpdateFailure('Profil güncellenemedi.'));
    }
  }

  @override
  Future<Result<String, Failure>> uploadAvatar({required String uid, required String filePath}) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('Profil resmini yüklemek için internet bağlantısı gerekiyor.'));
      }

      final downloadUrl = await remoteDataSource.uploadAvatar(uid: uid, filePath: filePath);

      // Update local cache
      final cached = await localDataSource.getProfile(uid);
      if (cached != null) {
        cached.avatarUrl = downloadUrl;
        cached.cachedAt = DateTime.now();
        await localDataSource.saveProfile(cached);
      }

      return Success(downloadUrl);
    } catch (e, stack) {
      LoggerService.e('Failed to upload avatar', e, stack);
      return const FailureResult(AvatarUploadFailure('Profil resmi yüklenemedi.'));
    }
  }

  @override
  Future<Result<void, Failure>> followUser({required String currentUid, required String targetUid}) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('Takip etmek için internet bağlantısı gerekiyor.'));
      }

      await remoteDataSource.followUser(currentUid: currentUid, targetUid: targetUid);

      // Force background update of cache for both users
      unawaited(_refreshCacheInBackground(currentUid));
      unawaited(_refreshCacheInBackground(targetUid));

      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to follow user', e, stack);
      return const FailureResult(FollowFailure('Takip işlemi başarısız oldu.'));
    }
  }

  @override
  Future<Result<void, Failure>> unfollowUser({required String currentUid, required String targetUid}) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('Takibi bırakmak için internet bağlantısı gerekiyor.'));
      }

      await remoteDataSource.unfollowUser(currentUid: currentUid, targetUid: targetUid);

      // Force background update of cache for both users
      unawaited(_refreshCacheInBackground(currentUid));
      unawaited(_refreshCacheInBackground(targetUid));

      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to unfollow user', e, stack);
      return const FailureResult(FollowFailure('Takibi bırakma işlemi başarısız oldu.'));
    }
  }

  Future<void> _refreshCacheInBackground(String uid) async {
    try {
      final remoteModel = await remoteDataSource.getProfile(uid);
      final cached = await localDataSource.getProfile(uid);
      await _syncCacheIfNeeded(cached, remoteModel);
    } catch (_) {}
  }

  @override
  Future<Result<List<UserProfile>, Failure>> getFollowers(String uid) async {
    try {
      final online = await _isOnline();
      if (!online) return const Success([]);

      final models = await remoteDataSource.getFollowers(uid);
      return Success(models.map((m) => UserProfileMapper.toEntity(m)).toList());
    } catch (e, stack) {
      LoggerService.e('Failed to get followers', e, stack);
      return const FailureResult(ServerFailure('Takipçiler yüklenemedi.'));
    }
  }

  @override
  Future<Result<List<UserProfile>, Failure>> getFollowing(String uid) async {
    try {
      final online = await _isOnline();
      if (!online) return const Success([]);

      final models = await remoteDataSource.getFollowing(uid);
      return Success(models.map((m) => UserProfileMapper.toEntity(m)).toList());
    } catch (e, stack) {
      LoggerService.e('Failed to get following', e, stack);
      return const FailureResult(ServerFailure('Takip edilenler yüklenemedi.'));
    }
  }

  @override
  Future<Result<List<SocialPost>, Failure>> getPosts(String uid) async {
    try {
      final online = await _isOnline();
      if (!online) return const Success([]);

      final models = await remoteDataSource.getPosts(uid);
      return Success(models.map((m) => m.toEntity()).toList());
    } catch (e, stack) {
      LoggerService.e('Failed to get posts', e, stack);
      return const FailureResult(ServerFailure('Gönderiler yüklenemedi.'));
    }
  }

  @override
  Future<Result<List<DiscoverMarker>, Failure>> getMemories(String uid) async {
    try {
      final online = await _isOnline();
      if (!online) return const Success([]);

      final models = await remoteDataSource.getMemories(uid);
      // Map DiscoverMarkerModel to DiscoverMarker entity using helper
      return Success(models.map((m) => DiscoverMarker(
        id: m.id,
        title: m.title,
        description: m.description,
        latitude: m.latitude,
        longitude: m.longitude,
        type: DiscoverMarkerType.fromString(m.type),
        imageUrl: m.imageUrl,
        geohash: m.geohash,
        createdAt: m.createdAt,
      )).toList());
    } catch (e, stack) {
      LoggerService.e('Failed to get memories', e, stack);
      return const FailureResult(ServerFailure('Anılar yüklenemedi.'));
    }
  }

  @override
  Future<Result<List<DiscoverMarker>, Failure>> getEvents(String uid) async {
    try {
      final online = await _isOnline();
      if (!online) return const Success([]);

      final models = await remoteDataSource.getEvents(uid);
      return Success(models.map((m) => DiscoverMarker(
        id: m.id,
        title: m.title,
        description: m.description,
        latitude: m.latitude,
        longitude: m.longitude,
        type: DiscoverMarkerType.fromString(m.type),
        imageUrl: m.imageUrl,
        geohash: m.geohash,
        createdAt: m.createdAt,
        startAt: m.startAt,
        endAt: m.endAt,
      )).toList());
    } catch (e, stack) {
      LoggerService.e('Failed to get events', e, stack);
      return const FailureResult(ServerFailure('Etkinlikler yüklenemedi.'));
    }
  }

  @override
  Future<Result<List<SocialPost>, Failure>> getSaved(String uid) async {
    try {
      final online = await _isOnline();
      if (!online) return const Success([]);

      final models = await remoteDataSource.getSaved(uid);
      return Success(models.map((m) => m.toEntity()).toList());
    } catch (e, stack) {
      LoggerService.e('Failed to get saved content', e, stack);
      return const FailureResult(ServerFailure('Kaydedilenler yüklenemedi.'));
    }
  }
}
