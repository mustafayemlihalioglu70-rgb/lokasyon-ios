import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../entities/user_statistics.dart';
import '../../../social_feed/domain/entities/social_post.dart';
import '../../../discover/domain/entities/discover_marker.dart';

abstract class ProfileRepository {
  Future<Result<UserProfile, Failure>> getProfile(String uid);
  
  Future<Result<UserStatistics, Failure>> getStatistics(String uid);

  Future<Result<void, Failure>> updateProfile(UserProfile profile);

  Future<Result<String, Failure>> uploadAvatar({required String uid, required String filePath});

  Future<Result<void, Failure>> followUser({required String currentUid, required String targetUid});

  Future<Result<void, Failure>> unfollowUser({required String currentUid, required String targetUid});

  Future<Result<List<UserProfile>, Failure>> getFollowers(String uid);

  Future<Result<List<UserProfile>, Failure>> getFollowing(String uid);

  Future<Result<List<SocialPost>, Failure>> getPosts(String uid);

  Future<Result<List<DiscoverMarker>, Failure>> getMemories(String uid);

  Future<Result<List<DiscoverMarker>, Failure>> getEvents(String uid);

  Future<Result<List<SocialPost>, Failure>> getSaved(String uid);
}
