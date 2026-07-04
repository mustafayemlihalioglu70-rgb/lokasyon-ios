import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/social_post.dart';
import '../../domain/entities/feed_attachment.dart';

class SocialPostModel {
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String locationId;
  final String locationName;
  final double latitude;
  final double longitude;
  final String caption;
  final List<String> imageUrls;
  final int likeCount;
  final int commentCount;
  final String visibility;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isBusinessAuthor;

  SocialPostModel({
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.locationId,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.caption,
    required this.imageUrls,
    required this.likeCount,
    required this.commentCount,
    required this.visibility,
    required this.createdAt,
    required this.updatedAt,
    this.isBusinessAuthor = false,
  });

  factory SocialPostModel.fromJson(Map<String, dynamic> json) {
    return SocialPostModel(
      postId: json['postId'] as String? ?? json['id'] as String? ?? '',
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Misafir',
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      locationId: json['locationId'] as String? ?? '',
      locationName: json['locationName'] as String? ?? 'Bilinmeyen Konum',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      caption: json['caption'] as String? ?? '',
      imageUrls: List<String>.from((json['imageUrls'] ?? json['images'] ?? <dynamic>[]) as Iterable),
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      visibility: json['visibility'] as String? ?? 'public',
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: json['updatedAt'] is Timestamp
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      isBusinessAuthor: json['isBusinessAuthor'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'postId': postId,
        'authorId': authorId,
        'authorName': authorName,
        'authorAvatarUrl': authorAvatarUrl,
        'locationId': locationId,
        'locationName': locationName,
        'latitude': latitude,
        'longitude': longitude,
        'caption': caption,
        'imageUrls': imageUrls,
        'likeCount': likeCount,
        'commentCount': commentCount,
        'visibility': visibility,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'isBusinessAuthor': isBusinessAuthor,
      };

  SocialPost toEntity({bool isLiked = false, bool isSaved = false}) {
    return SocialPost(
      postId: postId,
      authorId: authorId,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      locationId: locationId,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      caption: caption,
      attachments: imageUrls
          .map((url) => FeedAttachment(url: url, type: AttachmentType.image))
          .toList(),
      likeCount: likeCount,
      commentCount: commentCount,
      visibility: visibility,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isLiked: isLiked,
      isSaved: isSaved,
      isBusinessAuthor: isBusinessAuthor,
    );
  }
}
