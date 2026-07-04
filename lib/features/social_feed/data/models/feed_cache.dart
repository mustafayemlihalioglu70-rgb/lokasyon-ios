import 'package:isar/isar.dart';

part 'feed_cache.g.dart';

@collection
class FeedCache {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String postId;

  late String authorId;
  late String authorName;
  String? authorAvatarUrl;
  late String locationId;
  late String locationName;
  late double latitude;
  late double longitude;
  late String caption;
  late List<String> imageUrls;
  late int likeCount;
  late int commentCount;
  late String visibility;
  late DateTime createdAt;
  late DateTime updatedAt;
  late bool isLiked;
  late bool isSaved;
  late DateTime cachedAt;
}
