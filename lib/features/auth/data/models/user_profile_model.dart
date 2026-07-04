import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile_model.freezed.dart';
part 'user_profile_model.g.dart';

@freezed
class UserProfileModel with _$UserProfileModel {
  const factory UserProfileModel({
    required String uid,
    required String username,
    required String displayName,
    String? avatarUrl,
    String? avatarUrlThumbnail,
    String? avatarUrlMedium,
    required String city,
    required String role,
    required bool emailVerified,
    @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
    required DateTime createdAt,
    @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
    required DateTime updatedAt,
    String? bio,
    String? country,
    @Default(0) int followersCount,
    @Default(0) int followingCount,
    @Default(0) int memoryCount,
    @Default(0) int eventCount,
    @Default(0) int postCount,
    @Default(0) int totalLikesReceived,
  }) = _UserProfileModel;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      _$UserProfileModelFromJson(json);
}

DateTime _dateTimeFromTimestamp(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is String) return DateTime.parse(value);
  if (value is DateTime) return value;
  // If it's a Firestore Timestamp, it has a toDate() method. We can access it dynamically.
  try {
    return (value as dynamic).toDate() as DateTime;
  } catch (_) {
    return DateTime.now();
  }
}

dynamic _dateTimeToTimestamp(DateTime dateTime) {
  return dateTime.toIso8601String();
}
