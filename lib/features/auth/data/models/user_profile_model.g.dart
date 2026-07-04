// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserProfileModelImpl _$$UserProfileModelImplFromJson(
        Map<String, dynamic> json) =>
    _$UserProfileModelImpl(
      uid: json['uid'] as String,
      username: json['username'] as String,
      displayName: json['displayName'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      avatarUrlThumbnail: json['avatarUrlThumbnail'] as String?,
      avatarUrlMedium: json['avatarUrlMedium'] as String?,
      city: json['city'] as String,
      role: json['role'] as String,
      emailVerified: json['emailVerified'] as bool,
      createdAt: _dateTimeFromTimestamp(json['createdAt']),
      updatedAt: _dateTimeFromTimestamp(json['updatedAt']),
      bio: json['bio'] as String?,
      country: json['country'] as String?,
      followersCount: (json['followersCount'] as num?)?.toInt() ?? 0,
      followingCount: (json['followingCount'] as num?)?.toInt() ?? 0,
      memoryCount: (json['memoryCount'] as num?)?.toInt() ?? 0,
      eventCount: (json['eventCount'] as num?)?.toInt() ?? 0,
      postCount: (json['postCount'] as num?)?.toInt() ?? 0,
      totalLikesReceived: (json['totalLikesReceived'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$UserProfileModelImplToJson(
        _$UserProfileModelImpl instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'username': instance.username,
      'displayName': instance.displayName,
      'avatarUrl': instance.avatarUrl,
      'avatarUrlThumbnail': instance.avatarUrlThumbnail,
      'avatarUrlMedium': instance.avatarUrlMedium,
      'city': instance.city,
      'role': instance.role,
      'emailVerified': instance.emailVerified,
      'createdAt': _dateTimeToTimestamp(instance.createdAt),
      'updatedAt': _dateTimeToTimestamp(instance.updatedAt),
      'bio': instance.bio,
      'country': instance.country,
      'followersCount': instance.followersCount,
      'followingCount': instance.followingCount,
      'memoryCount': instance.memoryCount,
      'eventCount': instance.eventCount,
      'postCount': instance.postCount,
      'totalLikesReceived': instance.totalLikesReceived,
    };
