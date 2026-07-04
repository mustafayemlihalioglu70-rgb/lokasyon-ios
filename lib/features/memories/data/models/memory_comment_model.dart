import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/memory_comment.dart';

class MemoryCommentModel {
  final String id;
  final String memoryId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String content;
  final String? parentId;
  final DateTime createdAt;
  final int likeCount;

  MemoryCommentModel({
    required this.id,
    required this.memoryId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.content,
    this.parentId,
    required this.createdAt,
    required this.likeCount,
  });

  factory MemoryCommentModel.fromJson(Map<String, dynamic> json) {
    return MemoryCommentModel(
      id: json['commentId'] as String? ?? json['id'] as String? ?? '',
      memoryId: json['memoryId'] as String? ?? '',
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Anonim',
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      content: json['content'] as String? ?? '',
      parentId: json['parentId'] as String?,
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'memoryId': memoryId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'content': content,
      'parentId': parentId,
      'createdAt': FieldValue.serverTimestamp(),
      'likeCount': likeCount,
    };
  }

  MemoryComment toEntity({List<MemoryComment> replies = const []}) {
    return MemoryComment(
      id: id,
      memoryId: memoryId,
      authorId: authorId,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      content: content,
      parentId: parentId,
      createdAt: createdAt,
      likeCount: likeCount,
      replies: replies,
    );
  }
}
