import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_statistics.freezed.dart';

@freezed
class UserStatistics with _$UserStatistics {
  const factory UserStatistics({
    required int followerCount,
    required int followingCount,
    required int memoryCount,
    required int eventCount,
    required int postCount,
    required int totalLikesReceived,
  }) = _UserStatistics;
}
