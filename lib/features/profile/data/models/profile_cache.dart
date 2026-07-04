import 'package:isar/isar.dart';

part 'profile_cache.g.dart';

@collection
class ProfileCache {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String uid;

  late String username;
  late String displayName;
  String? bio;
  String? avatarUrl;
  String? avatarUrlThumbnail;
  String? avatarUrlMedium;
  String? city;
  String? country;

  late int followersCount;
  late int followingCount;
  late int memoryCount;
  late int eventCount;
  late int postCount;
  late int totalLikesReceived;

  late DateTime updatedAt;
  late DateTime cachedAt;
}
