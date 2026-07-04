enum StoryType { user, event, business }

class Story {
  final String storyId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final StoryType type;
  final List<String> mediaUrls;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? locationId;
  final String? locationName;

  const Story({
    required this.storyId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.type,
    required this.mediaUrls,
    required this.createdAt,
    required this.expiresAt,
    this.locationId,
    this.locationName,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
