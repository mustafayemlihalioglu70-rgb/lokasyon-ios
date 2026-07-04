import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/event_comment.dart';

class EventCommentModel {
  final String id;
  final String eventId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String content;
  final String? parentId;
  final DateTime createdAt;

  EventCommentModel({
    required this.id,
    required this.eventId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.content,
    this.parentId,
    required this.createdAt,
  });

  factory EventCommentModel.fromJson(Map<String, dynamic> json) {
    return EventCommentModel(
      id: json['commentId'] as String? ?? json['id'] as String? ?? '',
      eventId: json['eventId'] as String? ?? '',
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Anonim',
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      content: json['content'] as String? ?? '',
      parentId: json['parentId'] as String?,
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'content': content,
      'parentId': parentId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'eventId': eventId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'content': content,
      'parentId': parentId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  EventComment toEntity({List<EventComment> replies = const []}) {
    return EventComment(
      id: id,
      eventId: eventId,
      authorId: authorId,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      content: content,
      parentId: parentId,
      createdAt: createdAt,
      replies: replies,
    );
  }

  factory EventCommentModel.fromEntity(EventComment entity) {
    return EventCommentModel(
      id: entity.id,
      eventId: entity.eventId,
      authorId: entity.authorId,
      authorName: entity.authorName,
      authorAvatarUrl: entity.authorAvatarUrl,
      content: entity.content,
      parentId: entity.parentId,
      createdAt: entity.createdAt,
    );
  }
}
