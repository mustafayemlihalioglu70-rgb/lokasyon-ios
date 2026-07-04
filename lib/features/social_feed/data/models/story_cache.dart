import 'package:isar/isar.dart';

part 'story_cache.g.dart';

@collection
class StoryCache {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String storyId;

  late String authorId;
  late String authorName;
  String? authorAvatarUrl;
  late String type; // 'user', 'event', 'business'
  late List<String> mediaUrls;
  late DateTime createdAt;
  late DateTime expiresAt;
  String? locationId;
  String? locationName;
  late DateTime cachedAt;
}
