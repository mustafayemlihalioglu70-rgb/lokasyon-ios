import 'package:isar/isar.dart';

part 'memory_cache.g.dart';

@collection
class MemoryCache {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? remoteId;

  String? ownerId;
  String? ownerName;
  String? ownerAvatarUrl;
  String? title;
  String? description;
  double? latitude;
  double? longitude;
  String? city;
  String? country;
  List<String>? imageUrls;
  String? thumbnailUrl;
  int? likeCount;
  int? commentCount;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? isMockLocation;

  DateTime? cachedAt;
}
