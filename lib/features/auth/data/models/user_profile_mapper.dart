import '../../domain/entities/user_profile.dart';
import '../../../profile/domain/entities/user_statistics.dart';
import 'user_profile_model.dart';

class UserProfileMapper {
  UserProfileMapper._();

  static UserProfile toEntity(UserProfileModel model) {
    return UserProfile(
      uid: model.uid,
      username: model.username,
      displayName: model.displayName,
      avatarUrl: model.avatarUrl,
      avatarUrlThumbnail: model.avatarUrlThumbnail,
      avatarUrlMedium: model.avatarUrlMedium,
      city: model.city,
      role: model.role,
      emailVerified: model.emailVerified,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
      bio: model.bio,
      country: model.country,
    );
  }

  static UserProfileModel fromEntity(UserProfile entity) {
    return UserProfileModel(
      uid: entity.uid,
      username: entity.username,
      displayName: entity.displayName,
      avatarUrl: entity.avatarUrl,
      avatarUrlThumbnail: entity.avatarUrlThumbnail,
      avatarUrlMedium: entity.avatarUrlMedium,
      city: entity.city,
      role: entity.role,
      emailVerified: entity.emailVerified,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      bio: entity.bio,
      country: entity.country,
    );
  }

  static UserStatistics toStatisticsEntity(UserProfileModel model) {
    return UserStatistics(
      followerCount: model.followersCount,
      followingCount: model.followingCount,
      memoryCount: model.memoryCount,
      eventCount: model.eventCount,
      postCount: model.postCount,
      totalLikesReceived: model.totalLikesReceived,
    );
  }
}
