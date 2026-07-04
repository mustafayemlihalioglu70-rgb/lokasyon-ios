import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/story.dart';

class StoryModel {
  final String storyId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String type; // 'user', 'event', 'business'
  final List<String> mediaUrls;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? locationId;
  final String? locationName;

  StoryModel({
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

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      storyId: json['storyId'] as String? ?? json['id'] as String? ?? '',
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Bilinmeyen Kullanıcı',
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      type: json['type'] as String? ?? 'user',
      mediaUrls: List<String>.from((json['mediaUrls'] ?? <dynamic>[]) as Iterable),
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      expiresAt: json['expiresAt'] is Timestamp
          ? (json['expiresAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['expiresAt']?.toString() ?? '') ?? DateTime.now().add(const Duration(hours: 24)),
      locationId: json['locationId'] as String?,
      locationName: json['locationName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'storyId': storyId,
        'authorId': authorId,
        'authorName': authorName,
        'authorAvatarUrl': authorAvatarUrl,
        'type': type,
        'mediaUrls': mediaUrls,
        'createdAt': Timestamp.fromDate(createdAt),
        'expiresAt': Timestamp.fromDate(expiresAt),
        'locationId': locationId,
        'locationName': locationName,
      };

  Story toEntity() {
    return Story(
      storyId: storyId,
      authorId: authorId,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      type: StoryType.values.firstWhere(
        (t) => t.name == type,
        orElse: () => StoryType.user,
      ),
      mediaUrls: mediaUrls,
      createdAt: createdAt,
      expiresAt: expiresAt,
      locationId: locationId,
      locationName: locationName,
    );
  }
}
