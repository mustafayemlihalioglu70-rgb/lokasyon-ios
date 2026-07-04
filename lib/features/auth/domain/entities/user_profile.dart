import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';

@freezed
class UserIdentity with _$UserIdentity {
  const factory UserIdentity({
    required String uid,
    required String role,
    required bool emailVerified,
    required DateTime createdAt,
  }) = _UserIdentity;
}

@freezed
class PublicProfile with _$PublicProfile {
  const factory PublicProfile({
    required String username,
    required String displayName,
    String? avatarUrl,
    String? avatarUrlThumbnail,
    String? avatarUrlMedium,
    required String city,
    String? country,
    String? bio,
    required DateTime updatedAt,
  }) = _PublicProfile;
}

@freezed
class UserProfile with _$UserProfile {
  const UserProfile._();

  const factory UserProfile({
    required String uid,
    required String username,
    required String displayName,
    String? avatarUrl,
    String? avatarUrlThumbnail,
    String? avatarUrlMedium,
    required String city,
    required String role, // 'user', 'verified_business', 'admin'
    required bool emailVerified,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? bio,
    String? country,
  }) = _UserProfile;

  UserIdentity get identity => UserIdentity(
        uid: uid,
        role: role,
        emailVerified: emailVerified,
        createdAt: createdAt,
      );

  PublicProfile get publicProfile => PublicProfile(
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
        avatarUrlThumbnail: avatarUrlThumbnail,
        avatarUrlMedium: avatarUrlMedium,
        city: city,
        country: country,
        bio: bio,
        updatedAt: updatedAt,
      );
}
