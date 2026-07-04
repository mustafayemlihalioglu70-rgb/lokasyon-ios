import 'feed_attachment.dart';

class SocialPost {
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String locationId;
  final String locationName;
  final double latitude;
  final double longitude;
  final String caption;
  final List<FeedAttachment> attachments;
  final int likeCount;
  final int commentCount;
  final String visibility;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isLiked;
  final bool isSaved;
  final bool isBusinessAuthor;

  const SocialPost({
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.locationId,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.caption,
    required this.attachments,
    required this.likeCount,
    required this.commentCount,
    required this.visibility,
    required this.createdAt,
    required this.updatedAt,
    this.isLiked = false,
    this.isSaved = false,
    this.isBusinessAuthor = false,
  });

  SocialPost copyWith({
    String? postId,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    String? locationId,
    String? locationName,
    double? latitude,
    double? longitude,
    String? caption,
    List<FeedAttachment>? attachments,
    int? likeCount,
    int? commentCount,
    String? visibility,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isLiked,
    bool? isSaved,
    bool? isBusinessAuthor,
  }) {
    return SocialPost(
      postId: postId ?? this.postId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      caption: caption ?? this.caption,
      attachments: attachments ?? this.attachments,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      visibility: visibility ?? this.visibility,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      isBusinessAuthor: isBusinessAuthor ?? this.isBusinessAuthor,
    );
  }
}
